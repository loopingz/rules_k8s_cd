// Command vuln_policy evaluates Trivy/Grype reports against a policy.
//
// Exit codes: 0 pass, 1 violations, 2 error.
package main

import (
	"flag"
	"fmt"
	"io"
	"os"
	"strings"
	"text/tabwriter"
	"time"

	"loopingz.com/rules_k8s_cd/vuln_policy/pkg/finding"
	"loopingz.com/rules_k8s_cd/vuln_policy/pkg/policy"
)

type listFlag []string

func (l *listFlag) String() string     { return strings.Join(*l, ",") }
func (l *listFlag) Set(v string) error { *l = append(*l, v); return nil }

func splitInput(s string) (image, path string, err error) {
	i := strings.Index(s, "=")
	if i < 0 {
		return "", "", fmt.Errorf("invalid input %q (want IMAGE=JSON)", s)
	}
	image, path = s[:i], s[i+1:]
	if image == "" || path == "" {
		return "", "", fmt.Errorf("invalid input %q (want IMAGE=JSON)", s)
	}
	return image, path, nil
}

func parseAll(inputs []string, parse func(string, io.Reader) ([]finding.Finding, error)) ([]finding.Finding, error) {
	var out []finding.Finding
	for _, in := range inputs {
		image, path, err := splitInput(in)
		if err != nil {
			return nil, err
		}
		fs, err := func() ([]finding.Finding, error) {
			f, err := os.Open(path)
			if err != nil {
				return nil, err
			}
			defer f.Close()
			fs, err := parse(image, f)
			if err != nil {
				return nil, fmt.Errorf("%s: %w", path, err)
			}
			return fs, nil
		}()
		if err != nil {
			return nil, err
		}
		out = append(out, fs...)
	}
	return out, nil
}

func run(args []string, stdout, stderr io.Writer) int {
	fail := func(err error) int {
		fmt.Fprintf(stderr, "ERROR: %v\n", err)
		return 2
	}
	fl := flag.NewFlagSet("vuln_policy", flag.ContinueOnError)
	fl.SetOutput(stderr)
	var trivy, grype listFlag
	policyPath := fl.String("policy", "", "policy YAML file")
	today := fl.String("today", "", "override today's date (YYYY-MM-DD)")
	fl.Var(&trivy, "trivy", "IMAGE=trivy.json (repeatable)")
	fl.Var(&grype, "grype", "IMAGE=grype.json (repeatable)")
	if err := fl.Parse(args); err != nil {
		return 2
	}
	if *policyPath == "" {
		return fail(fmt.Errorf("--policy is required"))
	}
	if len(trivy)+len(grype) == 0 {
		return fail(fmt.Errorf("at least one --trivy or --grype input is required"))
	}
	now := time.Now().UTC()
	if *today != "" {
		t, err := time.Parse("2006-01-02", *today)
		if err != nil {
			return fail(fmt.Errorf("--today must be YYYY-MM-DD: %w", err))
		}
		now = t
	}
	pf, err := os.Open(*policyPath)
	if err != nil {
		return fail(err)
	}
	pol, err := policy.Load(pf)
	pf.Close()
	if err != nil {
		return fail(err)
	}
	all, err := parseAll(trivy, finding.ParseTrivy)
	if err != nil {
		return fail(err)
	}
	g, err := parseAll(grype, finding.ParseGrype)
	if err != nil {
		return fail(err)
	}
	merged := finding.Merge(append(all, g...))
	res := policy.Evaluate(pol, merged, now)

	for _, e := range res.Unused {
		fmt.Fprintf(stderr, "WARNING: exception %s matched no finding (%s)\n", e.ID, e.Reason)
	}
	report(stdout, pol, res, len(merged))
	if len(res.Violations) > 0 {
		return 1
	}
	return 0
}

func report(w io.Writer, pol policy.Policy, res policy.Result, total int) {
	if len(res.Violations) > 0 {
		tw := tabwriter.NewWriter(w, 0, 8, 2, ' ', 0)
		fmt.Fprintln(tw, "IMAGE\tID\tPACKAGE\tINSTALLED\tFIXED\tSEVERITY\tSCANNERS")
		for _, f := range res.Violations {
			fmt.Fprintf(tw, "%s\t%s\t%s\t%s\t%s\t%s\t%s\n", f.Image, strings.Join(f.IDs, ","),
				f.Package, f.Installed, f.Fixed, f.Severity, strings.Join(f.Scanners, ","))
		}
		tw.Flush()
	}
	for _, e := range res.Expired {
		fmt.Fprintf(w, "EXPIRED: %s (%s) expired %s\n", e.ID, e.Reason, e.Expires.Format("2006-01-02"))
	}
	var parts []string
	for _, s := range []finding.Severity{finding.Critical, finding.High, finding.Medium, finding.Low, finding.Unknown} {
		parts = append(parts, fmt.Sprintf("%d %s", res.Counts[s], s))
	}
	fmt.Fprintf(w, "%d findings: %s; %d suppressed (exceptions/only_fixed); %d violating fail_on=%s\n",
		total, strings.Join(parts, ", "), len(res.Suppressed), len(res.Violations), pol.FailOn)
}

func main() {
	os.Exit(run(os.Args[1:], os.Stdout, os.Stderr))
}
