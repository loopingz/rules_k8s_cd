package main

import (
	"bytes"
	"os"
	"path/filepath"
	"strings"
	"testing"
)

const td = "pkg/finding/testdata/"

func policyFile(t *testing.T, s string) string {
	t.Helper()
	p := filepath.Join(t.TempDir(), "policy.yaml")
	if err := os.WriteFile(p, []byte(s), 0o644); err != nil {
		t.Fatal(err)
	}
	return p
}

func do(args ...string) (int, string, string) {
	var out, errb bytes.Buffer
	code := run(args, &out, &errb)
	return code, out.String(), errb.String()
}

const critical = "fail_on: critical\nonly_fixed: false\nignore: []\n"

func TestRunViolationExit1(t *testing.T) {
	p := policyFile(t, critical)
	code, out, errs := do("--policy", p, "--trivy", "img="+td+"trivy_vulns.json", "--today", "2027-01-01")
	if code != 1 {
		t.Fatalf("code %d stderr %s", code, errs)
	}
	for _, s := range []string{"CVE-2024-0001", "openssl", "3.0.1", "3.0.2", "critical", "trivy"} {
		if !strings.Contains(out, s) {
			t.Errorf("stdout missing %q:\n%s", s, out)
		}
	}
}

func TestRunCleanExit0(t *testing.T) {
	p := policyFile(t, critical)
	code, out, errs := do("--policy", p, "--trivy", "img="+td+"trivy_clean.json", "--grype", "img="+td+"grype_clean.json")
	if code != 0 {
		t.Fatalf("code %d stderr %s", code, errs)
	}
	if !strings.Contains(out, "0 findings") {
		t.Errorf("no summary:\n%s", out)
	}
}

func TestRunErrorsExit2(t *testing.T) {
	p := policyFile(t, critical)
	garbage := filepath.Join(t.TempDir(), "g.json")
	os.WriteFile(garbage, []byte("not json"), 0o644)
	cases := map[string][]string{
		"garbage":    {"--policy", p, "--trivy", "img=" + garbage},
		"missing":    {"--policy", p, "--trivy", "img=/nonexistent.json"},
		"no inputs":  {"--policy", p},
		"no equals":  {"--policy", p, "--trivy", td + "trivy_clean.json"},
		"empty img":  {"--policy", p, "--trivy", "=" + td + "trivy_clean.json"},
		"empty path": {"--policy", p, "--trivy", "img="},
		"no policy":  {"--trivy", "img=" + td + "trivy_clean.json"},
		"bad policy": {"--policy", policyFile(t, "bogus: 1\n"), "--trivy", "img=" + td + "trivy_clean.json"},
		"bad today":  {"--policy", p, "--trivy", "img=" + td + "trivy_clean.json", "--today", "x"},
	}
	for name, args := range cases {
		if code, _, _ := do(args...); code != 2 {
			t.Errorf("%s: code %d, want 2", name, code)
		}
	}
}

func TestRunWarnsUnused(t *testing.T) {
	p := policyFile(t, "fail_on: critical\nignore:\n  - id: CVE-2099-9999\n    reason: r\n    expires: 2030-01-01\n")
	code, _, errs := do("--policy", p, "--trivy", "img="+td+"trivy_clean.json", "--today", "2027-01-01")
	if code != 0 {
		t.Fatalf("code %d: %s", code, errs)
	}
	if !strings.Contains(errs, "WARNING:") || !strings.Contains(errs, "CVE-2099-9999") {
		t.Errorf("stderr: %s", errs)
	}
}
