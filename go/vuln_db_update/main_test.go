package main

import (
	"bytes"
	"net/http"
	"net/http/httptest"
	"os"
	"path/filepath"
	"strings"
	"testing"
)

const (
	newTrivy = "sha256:1111111111111111111111111111111111111111111111111111111111111111"
	newJava  = "sha256:2222222222222222222222222222222222222222222222222222222222222222"
	newGrype = "3333333333333333333333333333333333333333333333333333333333333333"
	newPath  = "vulnerability-db_v6.1.10_2026-12-06T00:22:39Z_1.tar.zst"
)

func fakeServer(t *testing.T, fail bool) *httptest.Server {
	t.Helper()
	return httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		if fail {
			http.Error(w, "boom", 500)
			return
		}
		switch {
		case r.URL.Path == "/token":
			if !strings.Contains(r.URL.RawQuery, "scope=repository:") || !strings.Contains(r.URL.RawQuery, ":pull") {
				http.Error(w, "bad scope", 400)
				return
			}
			w.Write([]byte(`{"token":"tok"}`))
		case strings.HasPrefix(r.URL.Path, "/v2/"):
			if r.Method != http.MethodHead || r.Header.Get("Authorization") != "Bearer tok" ||
				r.Header.Get("Accept") != "application/vnd.oci.image.manifest.v1+json" {
				http.Error(w, "bad request", 400)
				return
			}
			d := newTrivy
			if strings.Contains(r.URL.Path, "java") {
				d = newJava
			}
			if strings.HasPrefix(r.URL.Path, "/v2/aquasec/") { // custom registry path
				d = strings.NewReplacer("1", "4", "2", "5").Replace(strings.TrimPrefix(d, "sha256:"))
				d = "sha256:" + d
			}
			w.Header().Set("Docker-Content-Digest", d)
		case r.URL.Path == "/latest.json":
			w.Write([]byte(`{"path":"` + newPath + `","checksum":"sha256:` + newGrype + `"}`))
		default:
			http.NotFound(w, r)
		}
	}))
}

func TestRewrite(t *testing.T) {
	in, err := os.ReadFile("testdata/MODULE.bazel.in")
	if err != nil {
		t.Fatal(err)
	}
	out, err := rewrite(in, newTrivy, newJava, newPath, newGrype)
	if err != nil {
		t.Fatal(err)
	}
	want := string(in)
	for _, p := range [][2]string{
		{"sha256:" + strings.Repeat("a", 64), newTrivy},
		{"sha256:" + strings.Repeat("b", 64), newJava},
		{"vulnerability-db_v6.1.0_old.tar.zst", newPath},
		{strings.Repeat("c", 64), newGrype},
	} {
		want = strings.Replace(want, p[0], p[1], 1)
	}
	if string(out) != want {
		t.Errorf("got:\n%s\nwant:\n%s", out, want)
	}
}

func TestRewriteKeepsPrefixAndMissingJava(t *testing.T) {
	in := `vuln_db.trivy(
    name = "t",
    digest = "sha256:` + strings.Repeat("a", 64) + `",
)
vuln_db.grype(
    name = "g",
    path = "p",
    sha256 = "sha256:` + strings.Repeat("c", 64) + `",
)
`
	out, err := rewrite([]byte(in), newTrivy, newJava, newPath, newGrype)
	if err != nil {
		t.Fatal(err)
	}
	s := string(out)
	if strings.Contains(s, "java_digest") || strings.Contains(s, newJava) {
		t.Errorf("java_digest added: %s", s)
	}
	if !strings.Contains(s, `sha256 = "sha256:`+newGrype+`"`) {
		t.Errorf("prefix not kept: %s", s)
	}
}

func TestRewriteNoVulnDB(t *testing.T) {
	_, err := rewrite([]byte(`bazel_dep(name = "x", version = "1")`), "a", "b", "c", "d")
	if err == nil || !strings.Contains(err.Error(), "no vuln_db.trivy or vuln_db.grype call found") {
		t.Errorf("err = %v", err)
	}
}

func TestLatestTrivyDigest(t *testing.T) {
	s := fakeServer(t, false)
	defer s.Close()
	got, err := latestTrivyDigest(s.Client(), s.URL, "aquasecurity/trivy-db", "2")
	if err != nil || got != newTrivy {
		t.Errorf("got %q, %v", got, err)
	}
	got, err = latestTrivyDigest(s.Client(), s.URL, "aquasecurity/trivy-java-db", "1")
	if err != nil || got != newJava {
		t.Errorf("got %q, %v", got, err)
	}
	f := fakeServer(t, true)
	defer f.Close()
	if _, err := latestTrivyDigest(f.Client(), f.URL, "aquasecurity/trivy-db", "2"); err == nil {
		t.Error("want error on 500")
	}
}

func TestLatestGrype(t *testing.T) {
	s := fakeServer(t, false)
	defer s.Close()
	p, sum, err := latestGrype(s.Client(), s.URL)
	if err != nil || p != newPath || sum != newGrype {
		t.Errorf("got %q %q %v", p, sum, err)
	}
	f := fakeServer(t, true)
	defer f.Close()
	if _, _, err := latestGrype(f.Client(), f.URL); err == nil {
		t.Error("want error on 500")
	}
}

func TestRunPerCallRegistry(t *testing.T) {
	s := fakeServer(t, false)
	defer s.Close()
	dir := t.TempDir()
	mod := filepath.Join(dir, "MODULE.bazel")
	in := `vuln_db.trivy(
    name = "a",
    digest = "sha256:` + strings.Repeat("a", 64) + `",
)
vuln_db.trivy(
    name = "b",
    registry = "mirror.example/aquasec",
    digest = "sha256:` + strings.Repeat("a", 64) + `",
    java_digest = "sha256:` + strings.Repeat("b", 64) + `",
)
vuln_db.grype(
    name = "g",
    path = "old",
    sha256 = "` + strings.Repeat("c", 64) + `",
)
`
	if err := os.WriteFile(mod, []byte(in), 0o644); err != nil {
		t.Fatal(err)
	}
	if err := run(mod, s.URL, s.URL, s.Client()); err != nil {
		t.Fatal(err)
	}
	got, _ := os.ReadFile(mod)
	custom := func(d string) string {
		return "sha256:" + strings.NewReplacer("1", "4", "2", "5").Replace(strings.TrimPrefix(d, "sha256:"))
	}
	want := `vuln_db.trivy(
    name = "a",
    digest = "` + newTrivy + `",
)
vuln_db.trivy(
    name = "b",
    registry = "mirror.example/aquasec",
    digest = "` + custom(newTrivy) + `",
    java_digest = "` + custom(newJava) + `",
)
vuln_db.grype(
    name = "g",
    path = "` + newPath + `",
    sha256 = "` + newGrype + `",
)
`
	if string(got) != want {
		t.Errorf("got:\n%s\nwant:\n%s", got, want)
	}
}

func TestLatestTrivyDigestHTMLToken(t *testing.T) {
	s := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		switch {
		case r.URL.Path == "/token":
			w.Header().Set("Content-Type", "text/html")
			w.Write([]byte("<html><body>Sign in</body></html>"))
		case strings.HasPrefix(r.URL.Path, "/v2/"):
			if r.Header.Get("Authorization") != "" {
				http.Error(w, "unexpected auth", 400)
				return
			}
			w.Header().Set("Docker-Content-Digest", newTrivy)
		default:
			http.NotFound(w, r)
		}
	}))
	defer s.Close()
	got, err := latestTrivyDigest(s.Client(), s.URL, "aquasec/trivy-db", "2")
	if err != nil || got != newTrivy {
		t.Errorf("got %q, %v", got, err)
	}
}

func TestLatestTrivyDigestTokenNotFound(t *testing.T) {
	s := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		if strings.HasPrefix(r.URL.Path, "/v2/") {
			w.Header().Set("Docker-Content-Digest", newTrivy)
			return
		}
		http.NotFound(w, r)
	}))
	defer s.Close()
	if got, err := latestTrivyDigest(s.Client(), s.URL, "aquasec/trivy-db", "2"); err != nil || got != newTrivy {
		t.Errorf("got %q, %v", got, err)
	}
}

func TestRewriteSkipsGrypeWithURLs(t *testing.T) {
	var warn bytes.Buffer
	warnOut = &warn
	defer func() { warnOut = os.Stderr }()
	in := `vuln_db.grype(
    name = "mirrored",
    path = "old",
    sha256 = "` + strings.Repeat("c", 64) + `",
    urls = ["https://mirror.example/old"],
)
vuln_db.grype(
    name = "plain",
    # urls = ["https://commented.example"],
    path = "old",
    sha256 = "` + strings.Repeat("c", 64) + `",
)
`
	out, err := rewrite([]byte(in), newTrivy, newJava, newPath, newGrype)
	if err != nil {
		t.Fatal(err)
	}
	want := strings.Replace(in, `path = "old",
    sha256 = "`+strings.Repeat("c", 64)+`",
)
`, `path = "`+newPath+`",
    sha256 = "`+newGrype+`",
)
`, 2)
	// Only the second call changes: restore the first.
	first := strings.Index(want, "name = \"plain\"")
	orig := strings.Index(in, "name = \"plain\"")
	want = in[:orig] + want[first:]
	if string(out) != want {
		t.Errorf("got:\n%s\nwant:\n%s", out, want)
	}
	w := warn.String()
	if !strings.Contains(w, "mirrored") || !strings.Contains(w, "mirror") || strings.Contains(w, "plain") {
		t.Errorf("warning = %q", w)
	}
}

func TestRewriteMissingAttrs(t *testing.T) {
	sum := strings.Repeat("c", 64)
	cases := map[string][2]string{
		"trivy digest": {"vuln_db.trivy(\n    name = \"tdb\",\n)\n", `vuln_db.trivy(name = "tdb"): no ` + "`digest"},
		"grype path":   {"vuln_db.grype(\n    name = \"gdb\",\n    sha256 = \"" + sum + "\",\n)\n", `vuln_db.grype(name = "gdb"): no ` + "`path"},
		"grype sha256": {"vuln_db.grype(\n    name = \"gdb\",\n    path = 'p',\n    sha256 = SUM,\n)\n", `vuln_db.grype(name = "gdb"): no ` + "`path"},
	}
	for name, c := range cases {
		_, err := rewrite([]byte(c[0]), newTrivy, newJava, newPath, newGrype)
		if err == nil || !strings.Contains(err.Error(), c[1]) {
			t.Errorf("%s: err = %v", name, err)
		}
	}
	_, err := rewrite([]byte("vuln_db.grype(\n    name = \"gdb\",\n    path = \"p\",\n    sha256 = SUM,\n)\n"), newTrivy, newJava, newPath, newGrype)
	if err == nil || !strings.Contains(err.Error(), "`sha256") {
		t.Errorf("sha256: err = %v", err)
	}
}
