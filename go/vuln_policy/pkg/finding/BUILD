load("@rules_go//go:def.bzl", "go_library", "go_test")

go_library(
    name = "finding",
    srcs = [
        "finding.go",
        "grype.go",
        "merge.go",
        "trivy.go",
    ],
    importpath = "loopingz.com/rules_k8s_cd/vuln_policy/pkg/finding",
    visibility = ["//go/vuln_policy:__subpackages__"],
)

exports_files(["testdata/trivy_vulns.json"])

filegroup(
    name = "testdata",
    srcs = glob(["testdata/**"]),
    visibility = ["//visibility:public"],
)

go_test(
    name = "finding_test",
    srcs = ["finding_test.go"],
    data = [":testdata"],
    embed = [":finding"],
)
