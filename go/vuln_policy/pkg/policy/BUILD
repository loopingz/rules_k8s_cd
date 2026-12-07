load("@rules_go//go:def.bzl", "go_library", "go_test")

go_library(
    name = "policy",
    srcs = ["policy.go"],
    importpath = "loopingz.com/rules_k8s_cd/vuln_policy/pkg/policy",
    visibility = ["//go/vuln_policy:__subpackages__"],
    deps = [
        "//go/vendor/gopkg.in/yaml.v3:yaml",
        "//go/vuln_policy/pkg/finding",
    ],
)

go_test(
    name = "policy_test",
    srcs = ["policy_test.go"],
    embed = [":policy"],
    deps = ["//go/vuln_policy/pkg/finding"],
)
