load("@aspect_bazel_lib//lib:transitions.bzl", "platform_transition_filegroup")
load("@bazel_skylib//rules:build_test.bzl", "build_test")
load("@rules_oci//oci:defs.bzl", "oci_load")
load("@rules_shell//shell:sh_test.bzl", "sh_test")
load("//lib:vuln.bzl", "vuln_test")
load(":vuln_tags_test.bzl", "vuln_tags_test_suite")

vuln_tags_test_suite(name = "vuln_tags_test")

# The evaluator exits 1 on a policy violation (fixture has a CRITICAL CVE).
sh_test(
    name = "evaluator_violation_fails_test",
    srcs = ["expect_failure.sh"],
    args = [
        "$(rootpath //go/vuln_policy)",
        "--policy",
        "$(rootpath violating-policy.yaml)",
        "--trivy",
        "img=$(rootpath //go/vuln_policy/pkg/finding:testdata/trivy_vulns.json)",
    ],
    data = [
        "violating-policy.yaml",
        "//go/vuln_policy",
        "//go/vuln_policy/pkg/finding:testdata/trivy_vulns.json",
    ],
)

oci_load(
    name = "nginx_load",
    image = "@nginx",
    repo_tags = ["nginx:test"],
    tags = ["manual"],
)

filegroup(
    name = "nginx_tar",
    srcs = [":nginx_load"],
    output_group = "tarball",
    tags = ["manual"],
)

platform(
    name = "linux_amd64",
    constraint_values = [
        "@platforms//cpu:x86_64",
        "@platforms//os:linux",
    ],
)

# The pulled image is linux/amd64 only: build the tarball for that platform whatever the host is.
platform_transition_filegroup(
    name = "nginx_tar_linux",
    srcs = [":nginx_tar"],
    tags = ["manual"],
    target_platform = ":linux_amd64",
)

# Manual e2e (needs network, downloads vulnerability DBs): bazel test //lib/tests/vuln:nginx_e2e
vuln_test(
    name = "nginx_e2e",
    srcs = [":nginx_tar_linux"],
    tags = ["manual"],
)

# Exercises analysis of the rule in CI without running scanners.
genrule(
    name = "empty_tar",
    outs = ["empty.tar"],
    cmd = "tar -cf $@ -T /dev/null",
    tags = ["manual"],
)

vuln_test(
    name = "analysis_only",
    srcs = [":empty_tar"],
    tags = ["manual"],
)

build_test(
    name = "vuln_test_build_test",
    targets = [":analysis_only"],
)
