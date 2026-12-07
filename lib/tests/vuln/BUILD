load("@aspect_bazel_lib//lib:transitions.bzl", "platform_transition_filegroup")
load("@bazel_skylib//rules:build_test.bzl", "build_test")
load("@rules_oci//oci:defs.bzl", "oci_load")
load("@rules_shell//shell:sh_test.bzl", "sh_test")
load("//lib:vuln.bzl", "vuln_test")
load(":vuln_analysis_test.bzl", "bad_grype_db_test", "missing_java_db_test", "missing_trivy_db_test")
load(":vuln_db_test.bzl", "vuln_db_test_suite")
load(":vuln_tags_test.bzl", "vuln_tags_test_suite")

vuln_tags_test_suite(name = "vuln_tags_test")

vuln_db_test_suite(name = "vuln_db_test")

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

# Manual e2e with pinned DBs (fetches ~1.4 GB once, then runs offline and is cached):
# bazel test --sandbox_default_allow_network=false //lib/tests/vuln:nginx_pinned_e2e
vuln_test(
    name = "nginx_pinned_e2e",
    srcs = [":nginx_tar_linux"],
    grype_db = "@grype_db//:db",
    policy = "only-fixed-policy.yaml",
    tags = ["manual"],
    trivy_db = "@trivy_db//:db",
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

filegroup(
    name = "fake_trivy_db",
    srcs = glob(["fake_db/trivy/**"]),
)

filegroup(
    name = "fake_trivy_db_nojava",
    srcs = glob(["fake_db/trivy_nojava/**"]),
)

filegroup(
    name = "fake_grype_db",
    srcs = ["fake_db/grype/fake.tar.zst"],
)

vuln_test(
    name = "analysis_pinned",
    srcs = [":empty_tar"],
    grype_db = ":fake_grype_db",
    tags = ["manual"],
    trivy_db = ":fake_trivy_db",
)

build_test(
    name = "vuln_test_build_test",
    targets = [
        ":analysis_only",
        ":analysis_pinned",
    ],
)

sh_test(
    name = "pinned_script_test",
    srcs = ["check_pinned_script.sh"],
    args = ["$(rootpath :analysis_pinned)"],
    data = [":analysis_pinned"],
)

vuln_test(
    name = "pinned_no_java_db",
    srcs = [":empty_tar"],
    scanners = ["trivy"],
    tags = ["manual"],
    trivy_db = ":fake_trivy_db_nojava",
)

missing_java_db_test(
    name = "missing_java_db_test",
    target_under_test = ":pinned_no_java_db",
)

vuln_test(
    name = "pinned_bad_trivy_db",
    srcs = [":empty_tar"],
    scanners = ["trivy"],
    tags = ["manual"],
    trivy_db = ":fake_grype_db",
)

missing_trivy_db_test(
    name = "missing_trivy_db_test",
    target_under_test = ":pinned_bad_trivy_db",
)

vuln_test(
    name = "pinned_bad_grype_db",
    srcs = [":empty_tar"],
    grype_db = ":fake_trivy_db",
    scanners = ["grype"],
    tags = ["manual"],
)

bad_grype_db_test(
    name = "bad_grype_db_test",
    target_under_test = ":pinned_bad_grype_db",
)
