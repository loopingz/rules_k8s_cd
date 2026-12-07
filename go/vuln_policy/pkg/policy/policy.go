// Package policy loads vulnerability policies and evaluates findings against them.
package policy

import (
	"fmt"
	"io"
	"time"

	"gopkg.in/yaml.v3"

	"loopingz.com/rules_k8s_cd/vuln_policy/pkg/finding"
)

const dateLayout = "2006-01-02"

// Exception suppresses a finding until (and including) Expires.
type Exception struct {
	ID      string
	Package string
	Reason  string
	Expires time.Time
}

// Policy is the parsed policy file.
type Policy struct {
	FailOn    finding.Severity
	OnlyFixed bool
	// FailOnUnknown makes findings of Unknown severity violations.
	FailOnUnknown bool
	Ignore        []Exception
}

// Result is the outcome of evaluating findings against a policy.
type Result struct {
	Violations, Suppressed []finding.Finding
	Expired, Unused        []Exception
	Counts                 map[finding.Severity]int
}

type rawException struct {
	ID      string `yaml:"id"`
	Package string `yaml:"package"`
	Reason  string `yaml:"reason"`
	Expires string `yaml:"expires"`
}

type rawPolicy struct {
	FailOn        string         `yaml:"fail_on"`
	OnlyFixed     bool           `yaml:"only_fixed"`
	FailOnUnknown bool           `yaml:"fail_on_unknown"`
	Ignore        []rawException `yaml:"ignore"`
}

// Load parses and validates a policy; unknown keys are errors.
func Load(r io.Reader) (Policy, error) {
	var raw rawPolicy
	dec := yaml.NewDecoder(r)
	dec.KnownFields(true)
	if err := dec.Decode(&raw); err != nil {
		return Policy{}, fmt.Errorf("policy: %w", err)
	}
	if raw.FailOn == "" {
		return Policy{}, fmt.Errorf("policy: fail_on is required")
	}
	sev, err := finding.ParseSeverity(raw.FailOn)
	if err != nil {
		return Policy{}, fmt.Errorf("policy: fail_on: %w", err)
	}
	p := Policy{FailOn: sev, OnlyFixed: raw.OnlyFixed, FailOnUnknown: raw.FailOnUnknown}
	for i, e := range raw.Ignore {
		if e.ID == "" {
			return Policy{}, fmt.Errorf("policy: ignore[%d]: id is required", i)
		}
		if e.Reason == "" {
			return Policy{}, fmt.Errorf("policy: ignore[%d] (%s): reason is required", i, e.ID)
		}
		if e.Expires == "" {
			return Policy{}, fmt.Errorf("policy: ignore[%d] (%s): expires is required", i, e.ID)
		}
		t, err := time.Parse(dateLayout, e.Expires)
		if err != nil {
			return Policy{}, fmt.Errorf("policy: ignore[%d] (%s): expires %q must be YYYY-MM-DD", i, e.ID, e.Expires)
		}
		p.Ignore = append(p.Ignore, Exception{ID: e.ID, Package: e.Package, Reason: e.Reason, Expires: t})
	}
	return p, nil
}

func (e Exception) matches(f finding.Finding) bool {
	if e.Package != "" && e.Package != f.Package {
		return false
	}
	for _, id := range f.IDs {
		if id == e.ID {
			return true
		}
	}
	return false
}

// Evaluate applies the policy to merged findings. An exception is active iff
// today (date compare) <= Expires.
func Evaluate(p Policy, fs []finding.Finding, today time.Time) Result {
	d := time.Date(today.Year(), today.Month(), today.Day(), 0, 0, 0, 0, time.UTC)
	res := Result{Counts: map[finding.Severity]int{}}
	used := make([]bool, len(p.Ignore))
	active := make([]bool, len(p.Ignore))
	for i, e := range p.Ignore {
		active[i] = !d.After(e.Expires)
		if !active[i] {
			res.Expired = append(res.Expired, e)
		}
	}
	for _, f := range fs {
		res.Counts[f.Severity]++
		suppressed := p.OnlyFixed && f.Fixed == ""
		for i, e := range p.Ignore {
			if active[i] && e.matches(f) {
				used[i] = true
				suppressed = true
			}
		}
		switch {
		case suppressed:
			res.Suppressed = append(res.Suppressed, f)
		case f.Severity >= p.FailOn || (p.FailOnUnknown && f.Severity == finding.Unknown):
			res.Violations = append(res.Violations, f)
		}
	}
	for i, e := range p.Ignore {
		if active[i] && !used[i] {
			res.Unused = append(res.Unused, e)
		}
	}
	return res
}
