package finding

import (
	"encoding/json"
	"fmt"
	"io"
)

type grypeReport struct {
	Matches *[]struct {
		Vulnerability struct {
			ID       string `json:"id"`
			Severity string `json:"severity"`
			Fix      struct {
				Versions []string `json:"versions"`
				State    string   `json:"state"`
			} `json:"fix"`
		} `json:"vulnerability"`
		RelatedVulnerabilities []struct {
			ID string `json:"id"`
		} `json:"relatedVulnerabilities"`
		Artifact struct {
			Name    string `json:"name"`
			Version string `json:"version"`
		} `json:"artifact"`
	} `json:"matches"`
}

// ParseGrype parses a Grype JSON report. A report without a matches array is
// an error, so garbage is never mistaken for a clean scan.
func ParseGrype(image string, r io.Reader) ([]Finding, error) {
	var rep grypeReport
	if err := json.NewDecoder(r).Decode(&rep); err != nil {
		return nil, fmt.Errorf("parse grype report for %s: %w", image, err)
	}
	if rep.Matches == nil {
		return nil, fmt.Errorf("parse grype report for %s: missing matches", image)
	}
	var out []Finding
	for _, m := range *rep.Matches {
		ids := []string{m.Vulnerability.ID}
		for _, rv := range m.RelatedVulnerabilities {
			if rv.ID != "" && !contains(ids, rv.ID) {
				ids = append(ids, rv.ID)
			}
		}
		fixed := ""
		if m.Vulnerability.Fix.State == "fixed" && len(m.Vulnerability.Fix.Versions) > 0 {
			fixed = m.Vulnerability.Fix.Versions[0]
		}
		out = append(out, Finding{
			Image:     image,
			IDs:       ids,
			Package:   m.Artifact.Name,
			Installed: m.Artifact.Version,
			Fixed:     fixed,
			Severity:  scannerSeverity(m.Vulnerability.Severity),
			Scanners:  []string{"grype"},
		})
	}
	return out, nil
}

func contains(l []string, s string) bool {
	for _, x := range l {
		if x == s {
			return true
		}
	}
	return false
}
