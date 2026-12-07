// Command vuln_db_update bumps the pinned vulnerability DBs in a MODULE.bazel.
package main

import (
	"encoding/json"
	"errors"
	"flag"
	"fmt"
	"io"
	"net/http"
	"net/url"
	"os"
	"path/filepath"
	"regexp"
	"strings"
)

const (
	defaultRegistry = "ghcr.io/aquasecurity"
	defaultGrypeURL = "https://grype.anchore.io/databases/v6"
)

func get(client *http.Client, method, u string, hdr map[string]string) (*http.Response, error) {
	req, err := http.NewRequest(method, u, nil)
	if err != nil {
		return nil, err
	}
	for k, v := range hdr {
		req.Header.Set(k, v)
	}
	resp, err := client.Do(req)
	if err != nil {
		return nil, err
	}
	if resp.StatusCode != http.StatusOK {
		resp.Body.Close()
		return nil, fmt.Errorf("%s %s: HTTP %d", method, u, resp.StatusCode)
	}
	return resp, nil
}

// latestTrivyDigest returns the manifest digest of repo:tag. registry is a base URL
// (e.g. https://ghcr.io) and repo the repository path (e.g. aquasecurity/trivy-db).
func latestTrivyDigest(client *http.Client, registry, repo, tag string) (string, error) {
	registry = strings.TrimRight(registry, "/")
	resp, err := get(client, http.MethodGet, registry+"/token?scope=repository:"+repo+":pull", nil)
	if err != nil {
		return "", err
	}
	defer resp.Body.Close()
	var tok struct {
		Token string `json:"token"`
	}
	if err := json.NewDecoder(resp.Body).Decode(&tok); err != nil {
		return "", fmt.Errorf("decoding token for %s: %w", repo, err)
	}
	hdr := map[string]string{"Accept": "application/vnd.oci.image.manifest.v1+json"}
	if tok.Token != "" {
		hdr["Authorization"] = "Bearer " + tok.Token
	}
	m, err := get(client, http.MethodHead, registry+"/v2/"+repo+"/manifests/"+tag, hdr)
	if err != nil {
		return "", err
	}
	m.Body.Close()
	d := m.Header.Get("Docker-Content-Digest")
	if !regexp.MustCompile(`^sha256:[0-9a-f]{64}$`).MatchString(d) {
		return "", fmt.Errorf("%s:%s: missing or invalid Docker-Content-Digest %q", repo, tag, d)
	}
	return d, nil
}

// latestGrype reads <base>/latest.json and returns the archive path and its bare sha256.
func latestGrype(client *http.Client, base string) (path, sha256 string, err error) {
	resp, err := get(client, http.MethodGet, strings.TrimRight(base, "/")+"/latest.json", nil)
	if err != nil {
		return "", "", err
	}
	defer resp.Body.Close()
	body, err := io.ReadAll(resp.Body)
	if err != nil {
		return "", "", err
	}
	var l struct {
		Path     string `json:"path"`
		Checksum string `json:"checksum"`
	}
	if err := json.Unmarshal(body, &l); err != nil {
		return "", "", fmt.Errorf("decoding latest.json: %w", err)
	}
	sha256 = strings.TrimPrefix(l.Checksum, "sha256:")
	if l.Path == "" || !regexp.MustCompile(`^[0-9a-f]{64}$`).MatchString(sha256) {
		return "", "", fmt.Errorf("latest.json: unexpected content %q", body)
	}
	return l.Path, sha256, nil
}

var callRe = regexp.MustCompile(`vuln_db\.(trivy|grype)\(`)

type call struct {
	kind       string
	start, end int // body span, between the parentheses
}

// findCalls locates vuln_db.trivy(...) / vuln_db.grype(...) bodies, skipping strings and comments.
func findCalls(src []byte) []call {
	var calls []call
	for _, loc := range callRe.FindAllSubmatchIndex(src, -1) {
		depth, i := 1, loc[1]
		for ; i < len(src) && depth > 0; i++ {
			switch src[i] {
			case '"', '\'':
				q := src[i]
				for i++; i < len(src) && src[i] != q; i++ {
					if src[i] == '\\' {
						i++
					}
				}
			case '#':
				for i < len(src) && src[i] != '\n' {
					i++
				}
			case '(':
				depth++
			case ')':
				depth--
			}
		}
		if depth == 0 {
			calls = append(calls, call{string(src[loc[2]:loc[3]]), loc[1], i - 1})
		}
	}
	return calls
}

func setAttr(body, attr string, f func(old string) string) string {
	re := regexp.MustCompile(`(?m)^(\s*` + attr + `\s*=\s*")([^"\n]*)(")`)
	return re.ReplaceAllStringFunc(body, func(m string) string {
		s := re.FindStringSubmatch(m)
		return s[1] + f(s[2]) + s[3]
	})
}

func attrValue(body, attr string) string {
	re := regexp.MustCompile(`(?m)^\s*` + attr + `\s*=\s*"([^"\n]*)"`)
	if m := re.FindStringSubmatch(body); m != nil {
		return m[1]
	}
	return ""
}

// rewrite replaces the pins inside vuln_db.trivy / vuln_db.grype calls, leaving all other bytes alone.
func rewrite(module []byte, trivy, java, grypePath, grypeSHA string) ([]byte, error) {
	calls := findCalls(module)
	if len(calls) == 0 {
		return nil, errors.New("no vuln_db.trivy or vuln_db.grype call found")
	}
	var out []byte
	pos := 0
	for _, c := range calls {
		body := string(module[c.start:c.end])
		if c.kind == "trivy" {
			body = setAttr(body, "digest", func(string) string { return trivy })
			body = setAttr(body, "java_digest", func(string) string { return java })
		} else {
			body = setAttr(body, "path", func(string) string { return grypePath })
			body = setAttr(body, "sha256", func(old string) string {
				if strings.HasPrefix(old, "sha256:") {
					return "sha256:" + grypeSHA
				}
				return grypeSHA
			})
		}
		out = append(out, module[pos:c.start]...)
		out = append(out, body...)
		pos = c.end
	}
	return append(out, module[pos:]...), nil
}

// trivyRegistry returns the registry (host/path) of the first vuln_db.trivy call.
func trivyRegistry(module []byte) string {
	for _, c := range findCalls(module) {
		if c.kind == "trivy" {
			if r := attrValue(string(module[c.start:c.end]), "registry"); r != "" {
				return r
			}
		}
	}
	return defaultRegistry
}

func hasTrivy(module []byte) (trivy, java bool) {
	for _, c := range findCalls(module) {
		if c.kind == "trivy" {
			trivy = true
			body := string(module[c.start:c.end])
			java = java || attrValue(body, "java_digest") != ""
		}
	}
	return
}

func hasGrype(module []byte) bool {
	for _, c := range findCalls(module) {
		if c.kind == "grype" {
			return true
		}
	}
	return false
}

func run(modulePath, registryURL, grypeURL string, client *http.Client) error {
	module, err := os.ReadFile(modulePath)
	if err != nil {
		return err
	}
	if len(findCalls(module)) == 0 {
		return errors.New("no vuln_db.trivy or vuln_db.grype call found")
	}
	var trivy, java, gPath, gSHA string
	if t, j := hasTrivy(module); t {
		reg := trivyRegistry(module)
		host, repoPath, _ := strings.Cut(reg, "/")
		base := registryURL
		if base == "" {
			base = "https://" + host
		}
		prefix := ""
		if repoPath != "" {
			prefix = repoPath + "/"
		}
		if trivy, err = latestTrivyDigest(client, base, prefix+"trivy-db", "2"); err != nil {
			return err
		}
		if j {
			if java, err = latestTrivyDigest(client, base, prefix+"trivy-java-db", "1"); err != nil {
				return err
			}
		}
	}
	if hasGrype(module) {
		if gPath, gSHA, err = latestGrype(client, grypeURL); err != nil {
			return err
		}
	}
	out, err := rewrite(module, trivy, java, gPath, gSHA)
	if err != nil {
		return err
	}
	return os.WriteFile(modulePath, out, 0o644)
}

func main() {
	module := flag.String("module", "", "MODULE.bazel to update (default $BUILD_WORKSPACE_DIRECTORY/MODULE.bazel)")
	registryURL := flag.String("registry-url", "", "override the registry base URL (tests)")
	grypeURL := flag.String("grype-url", defaultGrypeURL, "Grype database listing base URL")
	flag.Parse()
	if _, err := url.Parse(*grypeURL); err != nil {
		fmt.Fprintln(os.Stderr, "invalid --grype-url:", err)
		os.Exit(2)
	}
	if *module == "" {
		ws := os.Getenv("BUILD_WORKSPACE_DIRECTORY")
		if ws == "" {
			fmt.Fprintln(os.Stderr, "vuln_db_update: pass --module FILE or run via `bazel run` (BUILD_WORKSPACE_DIRECTORY unset)")
			os.Exit(2)
		}
		*module = filepath.Join(ws, "MODULE.bazel")
	}
	if err := run(*module, *registryURL, *grypeURL, http.DefaultClient); err != nil {
		fmt.Fprintln(os.Stderr, "vuln_db_update:", err)
		os.Exit(1)
	}
}
