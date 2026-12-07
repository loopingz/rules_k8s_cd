load("@rules_go//go:def.bzl", "go_binary", "go_library", "go_test")

go_library(
    name = "go_default_library",
    srcs = ["main.go"],
    importpath = "loopingz.com/rules_k8s_cd/vuln_policy",
    visibility = ["//visibility:private"],
    deps = [
        "//go/vuln_policy/pkg/finding",
        "//go/vuln_policy/pkg/policy",
    ],
)

go_binary(
    name = "vuln_policy",
    embed = [":go_default_library"],
    visibility = ["//visibility:public"],
)

go_test(
    name = "vuln_policy_test",
    srcs = ["main_test.go"],
    data = ["//go/vuln_policy/pkg/finding:testdata"],
    embed = [":go_default_library"],
)
