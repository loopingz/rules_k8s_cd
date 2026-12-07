package finding

import (
	"encoding/json"
	"fmt"
	"io"
	"strings"
)

type trivyReport struct {
	SchemaVersion *int `json:"SchemaVersion"`
	Results       []struct {
		Vulnerabilities []struct {
			VulnerabilityID  string `json:"VulnerabilityID"`
			PkgName          string `json:"PkgName"`
			InstalledVersion string `json:"InstalledVersion"`
			FixedVersion     string `json:"FixedVersion"`
			Severity         string `json:"Severity"`
		} `json:"Vulnerabilities"`
	} `json:"Results"`
}

// ParseTrivy parses a Trivy JSON report. A report without SchemaVersion is an
// error, so garbage is never mistaken for a clean scan.
func ParseTrivy(image string, r io.Reader) ([]Finding, error) {
	var rep trivyReport
	if err := json.NewDecoder(r).Decode(&rep); err != nil {
		return nil, fmt.Errorf("parse trivy report for %s: %w", image, err)
	}
	if rep.SchemaVersion == nil {
		return nil, fmt.Errorf("parse trivy report for %s: missing SchemaVersion", image)
	}
	var out []Finding
	for _, res := range rep.Results {
		for _, v := range res.Vulnerabilities {
			out = append(out, Finding{
				Image:     image,
				IDs:       []string{v.VulnerabilityID},
				Package:   v.PkgName,
				Installed: v.InstalledVersion,
				Fixed:     v.FixedVersion,
				Severity:  scannerSeverity(v.Severity),
				Scanners:  []string{"trivy"},
			})
		}
	}
	return out, nil
}

func scannerSeverity(s string) Severity {
	switch strings.ToLower(s) {
	case "critical":
		return Critical
	case "high":
		return High
	case "medium":
		return Medium
	case "low", "negligible":
		return Low
	}
	return Unknown
}
