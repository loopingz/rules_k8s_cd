package policy

import (
	"strings"
	"testing"
	"time"

	"loopingz.com/rules_k8s_cd/vuln_policy/pkg/finding"
)

func day(s string) time.Time {
	t, err := time.Parse("2006-01-02", s)
	if err != nil {
		panic(err)
	}
	return t
}

func mustLoad(t *testing.T, s string) Policy {
	t.Helper()
	p, err := Load(strings.NewReader(s))
	if err != nil {
		t.Fatal(err)
	}
	return p
}

func TestLoadValid(t *testing.T) {
	p := mustLoad(t, `
fail_on: high
only_fixed: true
ignore:
  - id: CVE-2024-0001
    package: openssl
    reason: not reachable
    expires: 2027-03-01
`)
	if p.FailOn != finding.High || !p.OnlyFixed || len(p.Ignore) != 1 {
		t.Fatalf("bad policy %+v", p)
	}
	e := p.Ignore[0]
	if e.ID != "CVE-2024-0001" || e.Package != "openssl" || e.Reason != "not reachable" || !e.Expires.Equal(day("2027-03-01")) {
		t.Fatalf("bad exception %+v", e)
	}
}

func TestLoadRejects(t *testing.T) {
	cases := map[string]string{
		"missing reason":  "fail_on: high\nignore:\n  - id: A\n    expires: 2027-03-01\n",
		"missing expires": "fail_on: high\nignore:\n  - id: A\n    reason: r\n",
		"bad date":        "fail_on: high\nignore:\n  - id: A\n    reason: r\n    expires: \"2027-3-1\"\n",
		"bad fail_on":     "fail_on: severe\n",
		"unknown key":     "fail_on: high\nseverity: high\n",
		"missing id":      "fail_on: high\nignore:\n  - reason: r\n    expires: 2027-03-01\n",
		"missing fail_on": "only_fixed: true\n",
	}
	for name, in := range cases {
		if _, err := Load(strings.NewReader(in)); err == nil {
			t.Errorf("%s: expected error", name)
		}
	}
}

func f(img, pkg, fixed string, sev finding.Severity, ids ...string) finding.Finding {
	return finding.Finding{Image: img, IDs: ids, Package: pkg, Installed: "1", Fixed: fixed, Severity: sev}
}

func TestFailOnThreshold(t *testing.T) {
	r := Evaluate(Policy{FailOn: finding.High}, []finding.Finding{
		f("a", "p1", "", finding.Critical, "C1"),
		f("a", "p2", "", finding.High, "C2"),
		f("a", "p3", "", finding.Medium, "C3"),
	}, day("2027-01-01"))
	if len(r.Violations) != 2 || r.Counts[finding.Medium] != 1 {
		t.Fatalf("%+v", r)
	}
}

func TestOnlyFixed(t *testing.T) {
	r := Evaluate(Policy{FailOn: finding.Low, OnlyFixed: true}, []finding.Finding{
		f("a", "p1", "", finding.High, "C1"),
		f("a", "p2", "2", finding.High, "C2"),
	}, day("2027-01-01"))
	if len(r.Violations) != 1 || len(r.Suppressed) != 1 || r.Suppressed[0].IDs[0] != "C1" {
		t.Fatalf("%+v", r)
	}
}

func exc(id, pkg, exp string) Exception {
	return Exception{ID: id, Package: pkg, Reason: "r", Expires: day(exp)}
}

func TestIgnoreMatchesAlias(t *testing.T) {
	p := Policy{FailOn: finding.Low, Ignore: []Exception{exc("CVE-2024-0001", "", "2027-03-01")}}
	r := Evaluate(p, []finding.Finding{f("a", "x", "", finding.High, "GHSA-xxxx-0001", "CVE-2024-0001")}, day("2027-01-01"))
	if len(r.Violations) != 0 || len(r.Suppressed) != 1 {
		t.Fatalf("%+v", r)
	}
}

func TestIgnorePackageScope(t *testing.T) {
	p := Policy{FailOn: finding.Low, Ignore: []Exception{exc("CVE-1", "openssl", "2027-03-01")}}
	r := Evaluate(p, []finding.Finding{
		f("a", "openssl", "", finding.High, "CVE-1"),
		f("a", "libssl3", "", finding.High, "CVE-1"),
	}, day("2027-01-01"))
	if len(r.Violations) != 1 || r.Violations[0].Package != "libssl3" {
		t.Fatalf("%+v", r)
	}
}

func TestExpiryBoundary(t *testing.T) {
	p := Policy{FailOn: finding.Low, Ignore: []Exception{exc("CVE-1", "", "2027-03-01")}}
	fs := []finding.Finding{f("a", "x", "", finding.High, "CVE-1")}
	r := Evaluate(p, fs, day("2027-03-01"))
	if len(r.Violations) != 0 || len(r.Expired) != 0 {
		t.Fatalf("on expiry day: %+v", r)
	}
	r = Evaluate(p, fs, day("2027-03-02"))
	if len(r.Violations) != 1 || len(r.Expired) != 1 {
		t.Fatalf("after expiry: %+v", r)
	}
}

func TestUnusedException(t *testing.T) {
	p := Policy{FailOn: finding.High, Ignore: []Exception{exc("CVE-9", "", "2027-03-01")}}
	r := Evaluate(p, []finding.Finding{f("a", "x", "", finding.High, "CVE-1")}, day("2027-01-01"))
	if len(r.Unused) != 1 || len(r.Violations) != 1 {
		t.Fatalf("%+v", r)
	}
}

func TestUnusedExceptionAcrossImages(t *testing.T) {
	p := Policy{FailOn: finding.High, Ignore: []Exception{exc("CVE-1", "", "2027-03-01")}}
	r := Evaluate(p, []finding.Finding{
		f("a", "x", "", finding.High, "CVE-1"),
		f("b", "y", "", finding.Low, "CVE-2"),
	}, day("2027-01-01"))
	if len(r.Unused) != 0 {
		t.Fatalf("%+v", r)
	}
}

func TestFailOnUnknown(t *testing.T) {
	fs := []finding.Finding{
		f("a", "p1", "", finding.Unknown, "U1"),
		f("a", "p2", "2", finding.Unknown, "U2"),
	}
	r := Evaluate(Policy{FailOn: finding.Low}, fs, day("2027-01-01"))
	if len(r.Violations) != 0 {
		t.Fatalf("fail_on_unknown=false: %+v", r)
	}
	r = Evaluate(Policy{FailOn: finding.Critical, FailOnUnknown: true}, fs, day("2027-01-01"))
	if len(r.Violations) != 2 {
		t.Fatalf("fail_on_unknown=true: %+v", r)
	}
	r = Evaluate(Policy{FailOn: finding.Critical, FailOnUnknown: true, OnlyFixed: true}, fs, day("2027-01-01"))
	if len(r.Violations) != 1 || r.Violations[0].IDs[0] != "U2" {
		t.Fatalf("only_fixed: %+v", r)
	}
	p := Policy{FailOn: finding.Critical, FailOnUnknown: true, Ignore: []Exception{exc("U2", "", "2027-03-01")}}
	r = Evaluate(p, fs[1:], day("2027-01-01"))
	if len(r.Violations) != 0 {
		t.Fatalf("ignore: %+v", r)
	}
}

func TestLoadFailOnUnknown(t *testing.T) {
	if p := mustLoad(t, "fail_on: high\nfail_on_unknown: true\n"); !p.FailOnUnknown {
		t.Fatal("fail_on_unknown not loaded")
	}
	if p := mustLoad(t, "fail_on: high\n"); p.FailOnUnknown {
		t.Fatal("fail_on_unknown must default to false")
	}
}
