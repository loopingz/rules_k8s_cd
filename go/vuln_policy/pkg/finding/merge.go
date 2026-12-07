package finding

import (
	"sort"
	"strings"
)

// Merge combines findings of the same image and package that share any id
// (cross-scanner aliases), keeping the max severity, the union of ids and
// scanners, and the first non-empty fixed version. Output is sorted by
// severity (desc) then first id.
func Merge(fs []Finding) []Finding {
	parent := make([]int, len(fs))
	for i := range parent {
		parent[i] = i
	}
	var find func(int) int
	find = func(x int) int {
		for parent[x] != x {
			parent[x] = parent[parent[x]]
			x = parent[x]
		}
		return x
	}
	seen := map[string]int{}
	for i, f := range fs {
		for _, id := range f.IDs {
			k := f.Image + "|" + f.Package + "|" + id
			if j, ok := seen[k]; ok {
				parent[find(i)] = find(j)
			} else {
				seen[k] = i
			}
		}
	}
	groups := map[int]*Finding{}
	var order []int
	for i, f := range fs {
		root := find(i)
		g, ok := groups[root]
		if !ok {
			c := f
			c.IDs = append([]string(nil), f.IDs...)
			c.Scanners = append([]string(nil), f.Scanners...)
			groups[root] = &c
			order = append(order, root)
			continue
		}
		for _, id := range f.IDs {
			if !contains(g.IDs, id) {
				g.IDs = append(g.IDs, id)
			}
		}
		for _, s := range f.Scanners {
			if !contains(g.Scanners, s) {
				g.Scanners = append(g.Scanners, s)
			}
		}
		if f.Severity > g.Severity {
			g.Severity = f.Severity
		}
		if g.Fixed == "" {
			g.Fixed = f.Fixed
		}
		if g.Installed == "" {
			g.Installed = f.Installed
		}
	}
	out := make([]Finding, 0, len(order))
	for _, root := range order {
		g := groups[root]
		sort.Strings(g.Scanners)
		for i, id := range g.IDs {
			if strings.HasPrefix(id, "CVE-") {
				copy(g.IDs[1:i+1], g.IDs[:i])
				g.IDs[0] = id
				break
			}
		}
		out = append(out, *g)
	}
	sort.SliceStable(out, func(i, j int) bool {
		if out[i].Severity != out[j].Severity {
			return out[i].Severity > out[j].Severity
		}
		return out[i].IDs[0] < out[j].IDs[0]
	})
	return out
}
