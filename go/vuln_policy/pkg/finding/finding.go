// Package finding defines the normalized vulnerability finding model and the
// parsers for Trivy and Grype JSON reports.
package finding

import (
	"fmt"
	"strings"
)

// Severity is an ordered vulnerability severity.
type Severity int

const (
	Unknown Severity = iota
	Low
	Medium
	High
	Critical
)

// ParseSeverity parses critical|high|medium|low (case-insensitive).
func ParseSeverity(s string) (Severity, error) {
	switch strings.ToLower(strings.TrimSpace(s)) {
	case "critical":
		return Critical, nil
	case "high":
		return High, nil
	case "medium":
		return Medium, nil
	case "low":
		return Low, nil
	}
	return Unknown, fmt.Errorf("invalid severity %q (want critical|high|medium|low)", s)
}

func (s Severity) String() string {
	switch s {
	case Critical:
		return "critical"
	case High:
		return "high"
	case Medium:
		return "medium"
	case Low:
		return "low"
	}
	return "unknown"
}

// Finding is one vulnerability affecting one package of one image.
type Finding struct {
	Image     string
	IDs       []string // primary first
	Package   string
	Installed string
	Fixed     string
	Severity  Severity
	Scanners  []string
}
