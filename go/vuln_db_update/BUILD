load("@rules_go//go:def.bzl", "go_binary", "go_library", "go_test")

go_library(
    name = "go_default_library",
    srcs = ["main.go"],
    importpath = "loopingz.com/rules_k8s_cd/vuln_db_update",
    visibility = ["//visibility:private"],
    deps = [],
)

go_binary(
    name = "vuln_db_update",
    embed = [":go_default_library"],
    visibility = ["//visibility:public"],
)

go_test(
    name = "vuln_db_update_test",
    srcs = ["main_test.go"],
    data = glob(["testdata/**"]),
    embed = [":go_default_library"],
)
