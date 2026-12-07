"""Rule that scans OCI image tarballs with Trivy and/or Grype and gates on a vulnerability policy."""

_SCANNERS = ["trivy", "grype"]

def vuln_test_tags(scanners, trivy_db, grype_db, tags):
    """Computes the tags of a vuln_test target.

    Args:
        scanners: Selected scanners ("trivy", "grype").
        trivy_db: Pinned Trivy DB label or None.
        grype_db: Pinned Grype DB label or None.
        tags: User supplied tags.

    Returns:
        The tags, plus `requires-network` and `external` when a selected scanner has no pinned DB.
    """
    result = list(tags)
    live = ("trivy" in scanners and not trivy_db) or ("grype" in scanners and not grype_db)
    if live:
        for t in ["requires-network", "external"]:
            if t not in result:
                result.append(t)
    return result

def _vuln_test_impl(ctx):
    scanners = ctx.attr.scanners
    if not scanners:
        fail("vuln_test: scanners must not be empty")
    for s in scanners:
        if s not in _SCANNERS:
            fail("vuln_test: unknown scanner '%s', expected one of %s" % (s, _SCANNERS))

    tools = []
    lines = [
        "#!/usr/bin/env bash",
        "set -uo pipefail",
        "out=\"$TEST_TMPDIR/scans\"",
        "mkdir -p \"$out\"",
        "run() { \"$@\" || { echo \"scanner failed (exit $?): $*\" >&2; exit 2; }; }",
    ]
    if "trivy" in scanners:
        trivy = ctx.toolchains["@rules_k8s_cd//lib:trivy_toolchain_type"].trivyinfo.bin
        tools.append(trivy)
    if "grype" in scanners:
        grype = ctx.toolchains["@rules_k8s_cd//lib:grype_toolchain_type"].grypeinfo.bin
        tools.append(grype)

    # TODO(task 4): when ctx.file.trivy_db / grype_db are set, use them instead of downloading.
    eval_args = ["--policy", ctx.file.policy.short_path]
    for i, src in enumerate(ctx.files.srcs):
        if "trivy" in scanners:
            json = "$out/%d.trivy.json" % i
            lines.append("run %s image --input %s --scanners vuln --format json --exit-code 0 --output %s --cache-dir \"$TEST_TMPDIR/trivy-cache\"" % (
                trivy.short_path,
                src.short_path,
                json,
            ))
            eval_args += ["--trivy", "%s=%s" % (src.short_path, json)]
        if "grype" in scanners:
            json = "$out/%d.grype.json" % i
            lines.append("GRYPE_DB_CACHE_DIR=\"$TEST_TMPDIR/grype-db\" run %s %s -o json --file %s" % (
                grype.short_path,
                src.short_path,
                json,
            ))
            eval_args += ["--grype", "%s=%s" % (src.short_path, json)]
    lines.append("exec %s %s" % (ctx.executable._evaluator.short_path, " ".join(['"%s"' % a for a in eval_args])))

    ctx.actions.write(
        output = ctx.outputs.test,
        content = "\n".join(lines) + "\n",
        is_executable = True,
    )

    runfiles = ctx.runfiles(files = tools + ctx.files.srcs + [ctx.file.policy] + ctx.files.trivy_db + ctx.files.grype_db)
    runfiles = runfiles.merge(ctx.attr._evaluator[DefaultInfo].default_runfiles)
    runfiles = runfiles.merge(ctx.runfiles(files = [ctx.executable._evaluator]))
    return [DefaultInfo(executable = ctx.outputs.test, runfiles = runfiles)]

_vuln_test = rule(
    implementation = _vuln_test_impl,
    doc = "Scans image tarballs with Trivy and/or Grype and fails when findings violate the policy.",
    attrs = {
        "srcs": attr.label_list(
            mandatory = True,
            allow_files = [".tar"],
            doc = "Image tarballs (docker/OCI archive) to scan.",
        ),
        "scanners": attr.string_list(
            default = ["trivy", "grype"],
            doc = "Scanners to run: any non-empty subset of trivy, grype.",
        ),
        "policy": attr.label(
            default = Label("//lib/vuln/policies:critical.yaml"),
            allow_single_file = [".yaml"],
            doc = "Policy YAML file.",
        ),
        "trivy_db": attr.label(
            allow_single_file = True,
            doc = "Pinned Trivy vulnerability DB (offline mode).",
        ),
        "grype_db": attr.label(
            allow_single_file = True,
            doc = "Pinned Grype vulnerability DB (offline mode).",
        ),
        "_evaluator": attr.label(
            default = Label("//go/vuln_policy"),
            cfg = "exec",
            executable = True,
        ),
    },
    toolchains = [
        "@rules_k8s_cd//lib:trivy_toolchain_type",
        "@rules_k8s_cd//lib:grype_toolchain_type",
    ],
    outputs = {"test": "%{name}.sh"},
    test = True,
)

def vuln_test(
        name,
        srcs,
        scanners = ["trivy", "grype"],
        policy = Label("//lib/vuln/policies:critical.yaml"),
        trivy_db = None,
        grype_db = None,
        **kwargs):
    """Scans image tarballs and fails the test when findings violate the policy.

    Without a pinned DB the scanner downloads its vulnerability DB, so the test is tagged
    `requires-network` and `external`.

    Args:
        name: Target name.
        srcs: Image tarballs to scan.
        scanners: Scanners to run, a non-empty subset of ["trivy", "grype"].
        policy: Policy YAML, defaults to the `critical` preset.
        trivy_db: Optional pinned Trivy DB.
        grype_db: Optional pinned Grype DB.
        **kwargs: Additional arguments passed to the rule (tags are extended).
    """
    if not scanners:
        fail("vuln_test: scanners must not be empty")
    for s in scanners:
        if s not in _SCANNERS:
            fail("vuln_test: unknown scanner '%s', expected one of %s" % (s, _SCANNERS))
    tags = vuln_test_tags(scanners, trivy_db, grype_db, kwargs.pop("tags", []))
    _vuln_test(
        name = name,
        srcs = srcs,
        scanners = scanners,
        policy = policy,
        trivy_db = trivy_db,
        grype_db = grype_db,
        tags = tags,
        **kwargs
    )
