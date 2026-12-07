package finding

import (
	"os"
	"reflect"
	"strings"
	"testing"
)

func open(t *testing.T, name string) *os.File {
	t.Helper()
	f, err := os.Open("testdata/" + name)
	if err != nil {
		t.Fatal(err)
	}
	t.Cleanup(func() { f.Close() })
	return f
}

func find(t *testing.T, fs []Finding, id string) Finding {
	t.Helper()
	for _, f := range fs {
		for _, i := range f.IDs {
			if i == id {
				return f
			}
		}
	}
	t.Fatalf("no finding %s in %+v", id, fs)
	return Finding{}
}

func TestParseTrivy(t *testing.T) {
	fs, err := ParseTrivy("img:1", open(t, "trivy_vulns.json"))
	if err != nil {
		t.Fatal(err)
	}
	if len(fs) != 3 {
		t.Fatalf("got %d", len(fs))
	}
	f := find(t, fs, "CVE-2024-0001")
	if !reflect.DeepEqual(f.IDs, []string{"CVE-2024-0001"}) || f.Package != "openssl" || f.Fixed != "3.0.2" ||
		f.Severity != Critical || !reflect.DeepEqual(f.Scanners, []string{"trivy"}) || f.Image != "img:1" || f.Installed != "3.0.1" {
		t.Errorf("bad %+v", f)
	}
	if g := find(t, fs, "CVE-2024-0002"); g.Fixed != "" || g.Severity != High {
		t.Errorf("bad %+v", g)
	}
	if g := find(t, fs, "CVE-2024-0003"); g.Severity != Unknown {
		t.Errorf("bad %+v", g)
	}
}

func TestParseGrype(t *testing.T) {
	fs, err := ParseGrype("img:1", open(t, "grype_vulns.json"))
	if err != nil {
		t.Fatal(err)
	}
	f := find(t, fs, "GHSA-xxxx-0001")
	if !reflect.DeepEqual(f.IDs, []string{"GHSA-xxxx-0001", "CVE-2024-0001"}) || f.Severity != High || f.Fixed != "3.0.2" ||
		f.Package != "openssl" || !reflect.DeepEqual(f.Scanners, []string{"grype"}) {
		t.Errorf("bad %+v", f)
	}
	if g := find(t, fs, "CVE-2024-0010"); g.Severity != Low || g.Fixed != "" {
		t.Errorf("bad %+v", g)
	}
	if g := find(t, fs, "CVE-2024-0011"); g.Fixed != "" {
		t.Errorf("not-fixed must have empty Fixed: %+v", g)
	}
}

func TestParseNoFindings(t *testing.T) {
	fs, err := ParseTrivy("i", open(t, "trivy_clean.json"))
	if err != nil || len(fs) != 0 {
		t.Errorf("trivy: %v %v", fs, err)
	}
	fs, err = ParseGrype("i", open(t, "grype_clean.json"))
	if err != nil || len(fs) != 0 {
		t.Errorf("grype: %v %v", fs, err)
	}
}

func TestParseRejectsGarbage(t *testing.T) {
	for _, in := range []string{"", "not json", "{}"} {
		if _, err := ParseTrivy("i", strings.NewReader(in)); err == nil {
			t.Errorf("trivy %q: want error", in)
		}
		if _, err := ParseGrype("i", strings.NewReader(in)); err == nil {
			t.Errorf("grype %q: want error", in)
		}
	}
}

func tf(img, id, pkg string, s Severity) Finding {
	return Finding{Image: img, IDs: []string{id}, Package: pkg, Severity: s, Scanners: []string{"trivy"}}
}

func gf(img, pkg string, s Severity, ids ...string) Finding {
	return Finding{Image: img, IDs: ids, Package: pkg, Severity: s, Scanners: []string{"grype"}}
}

func TestMergeByAlias(t *testing.T) {
	out := Merge([]Finding{tf("a", "CVE-2024-0001", "openssl", High), gf("a", "openssl", High, "GHSA-xxxx-0001", "CVE-2024-0001")})
	if len(out) != 1 {
		t.Fatalf("got %+v", out)
	}
	if !reflect.DeepEqual(out[0].Scanners, []string{"grype", "trivy"}) {
		t.Errorf("scanners %v", out[0].Scanners)
	}
	if out[0].IDs[0] != "CVE-2024-0001" || len(out[0].IDs) != 2 {
		t.Errorf("ids %v", out[0].IDs)
	}
}

func TestMergeKeepsHighestSeverity(t *testing.T) {
	out := Merge([]Finding{tf("a", "CVE-1", "p", Critical), gf("a", "p", High, "GHSA-1", "CVE-1")})
	if len(out) != 1 || out[0].Severity != Critical {
		t.Errorf("got %+v", out)
	}
}

func TestMergeKeepsImagesApart(t *testing.T) {
	if out := Merge([]Finding{tf("a", "CVE-1", "p", High), tf("b", "CVE-1", "p", High)}); len(out) != 2 {
		t.Errorf("got %+v", out)
	}
}

func TestMergeDifferentPackages(t *testing.T) {
	if out := Merge([]Finding{tf("a", "CVE-1", "openssl", High), tf("a", "CVE-1", "libssl3", High)}); len(out) != 2 {
		t.Errorf("got %+v", out)
	}
}

func TestParseSeverity(t *testing.T) {
	if s, err := ParseSeverity("HiGh"); err != nil || s != High || s.String() != "high" {
		t.Errorf("%v %v", s, err)
	}
	if _, err := ParseSeverity("bogus"); err == nil {
		t.Error("want error")
	}
}
