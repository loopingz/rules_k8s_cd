"""Rule that scans OCI image tarballs with Trivy and/or Grype and gates on a vulnerability policy."""

load("@bazel_skylib//lib:shell.bzl", "shell")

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

def _db_dir(files, dirname, marker, attr_name):
    """Returns the short_path of the `<dirname>/` dir holding `marker`, or None (fails if attr_name is set)."""
    suffix = "/%s/%s" % (dirname, marker)
    dirs = [f.short_path[:-len(marker) - 1] for f in files if ("/" + f.short_path).endswith(suffix)]
    if len(dirs) > 1:
        fail("vuln_test: several %s/%s found: %s" % (dirname, marker, dirs))
    if not dirs:
        if attr_name:
            fail("vuln_test: %s has no %s/%s file" % (attr_name, dirname, marker))
        return None
    return dirs[0]

def _vuln_test_impl(ctx):
    scanners = ctx.attr.scanners
    if not scanners:
        fail("vuln_test: scanners must not be empty")
    for s in scanners:
        if s not in _SCANNERS:
            fail("vuln_test: unknown scanner '%s', expected one of %s" % (s, _SCANNERS))

    tools = []
    trivy = None
    grype = None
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

    # Pinned DBs (layouts checked on 2026-12-06 with trivy 0.77.0 / grype 0.122.1):
    # - Trivy: `--cache-dir` whose `db/` and `java-db/` are read-only symlinks into runfiles works with
    #   `--skip-db-update --skip-java-db-update` (the fanal cache stays in $TEST_TMPDIR). The Java DB is
    #   required even for images without jars: trivy opens it during every layer's post-analysis.
    # - Grype: a read-only cache dir holding only `6/vulnerability.db` is rejected ("no import metadata
    #   file at .../6/import.json", an xxh64 digest of the DB). So the pinned DB stays a `.tar.zst`
    #   archive and the test runs `grype db import` into $TEST_TMPDIR/grype-db (~50s, ~3.7 GB) before
    #   scanning. A cache dir that already has `6/import.json` next to `6/vulnerability.db` is used as is.
    trivy_flags = "--cache-dir \"$TEST_TMPDIR/trivy-cache\""
    if "trivy" in scanners and ctx.files.trivy_db:
        db_dir = _db_dir(ctx.files.trivy_db, "db", "metadata.json", "trivy_db")
        java_dir = _db_dir(ctx.files.trivy_db, "java-db", "metadata.json", None)
        if not java_dir:
            fail("vuln_test: trivy_db %s has no java-db/metadata.json; trivy needs the Java DB even with --skip-java-db-update (set java_digest in vuln_db.trivy)" % ctx.attr.trivy_db.label)
        lines += [
            "mkdir -p \"$TEST_TMPDIR/trivy-cache\"",
            "ln -sfn \"$PWD/\"%s \"$TEST_TMPDIR/trivy-cache/db\"" % shell.quote(db_dir),
            "ln -sfn \"$PWD/\"%s \"$TEST_TMPDIR/trivy-cache/java-db\"" % shell.quote(java_dir),
        ]
        trivy_flags += " --skip-db-update --skip-java-db-update --offline-scan --skip-version-check"

    grype_env = "GRYPE_DB_CACHE_DIR=\"$TEST_TMPDIR/grype-db\""
    if "grype" in scanners and ctx.files.grype_db:
        offline_env = "GRYPE_DB_AUTO_UPDATE=false GRYPE_DB_VALIDATE_AGE=false GRYPE_CHECK_FOR_APP_UPDATE=false"
        archives = [f for f in ctx.files.grype_db if f.basename.endswith(".tar.zst")]
        cache_root = _db_dir(ctx.files.grype_db, "6", "import.json", None)
        if cache_root and _db_dir(ctx.files.grype_db, "6", "vulnerability.db", None):
            grype_env = "GRYPE_DB_CACHE_DIR=\"$PWD/\"%s" % shell.quote(cache_root.rpartition("/")[0])
        elif len(archives) == 1:
            lines.append("%s %s run %s db import %s" % (grype_env, offline_env, shell.quote(grype.short_path), shell.quote(archives[0].short_path)))
        else:
            fail("vuln_test: grype_db %s must hold exactly one .tar.zst DB archive or a 6/vulnerability.db + 6/import.json cache dir" % ctx.attr.grype_db.label)
        grype_env += " " + offline_env

    eval_args = ["--policy", shell.quote(ctx.file.policy.short_path)]
    for i, src in enumerate(ctx.files.srcs):
        if "trivy" in scanners:
            json = "$out/%d.trivy.json" % i
            lines.append("run %s image --input %s --scanners vuln --format json --exit-code 0 --output %s %s" % (
                shell.quote(trivy.short_path),
                shell.quote(src.short_path),
                "\"%s\"" % json,
                trivy_flags,
            ))
            eval_args += ["--trivy", shell.quote(src.short_path + "=") + "\"%s\"" % json]
        if "grype" in scanners:
            json = "$out/%d.grype.json" % i
            lines.append("%s run %s %s -o json --file %s" % (
                grype_env,
                shell.quote(grype.short_path),
                shell.quote(src.short_path),
                "\"%s\"" % json,
            ))
            eval_args += ["--grype", shell.quote(src.short_path + "=") + "\"%s\"" % json]
    lines.append("exec %s %s" % (shell.quote(ctx.executable._evaluator.short_path), " ".join(eval_args)))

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
            allow_files = True,
            doc = "Pinned Trivy DB: files laid out as `db/{trivy.db,metadata.json}` and `java-db/{trivy-java.db,metadata.json}`.",
        ),
        "grype_db": attr.label(
            allow_files = True,
            doc = "Pinned Grype DB: one v6 `.tar.zst` archive, or a cache dir `6/{vulnerability.db,import.json}`.",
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
    `requires-network` and `external`. With a pinned DB for every selected scanner (see the
    `vuln_db` module extension and docs/vuln-db.md) the scan runs offline and the result is cached.

    Policy file
    -----------

    `policy` is a YAML file; unknown keys are rejected. Presets, selectable by label:
    `@rules_k8s_cd//lib/vuln/policies:critical.yaml` (default, `fail_on: critical`) and
    `@rules_k8s_cd//lib/vuln/policies:high.yaml` (`fail_on: high`).

    ```yaml
    fail_on: high            # required: critical | high | medium | low
    only_fixed: false        # optional: ignore findings that have no fixed version yet
    fail_on_unknown: false   # optional: also fail on findings of Unknown severity
    ignore:                  # optional exceptions
      - id: CVE-2024-12345   # CVE or GHSA id; matches any alias of a finding
        package: openssl     # optional: restrict the exception to this package
        reason: not reachable from our code   # required
        expires: 2027-03-01  # required, YYYY-MM-DD
    ```

    * A finding is a violation when its severity is at or above `fail_on`. Severities are
      critical > high > medium > low > unknown; Grype's `Negligible` maps to low, and findings
      with no or an unrecognized severity are unknown, ranking below low. They only fail the test
      with `fail_on_unknown: true`.
    * `only_fixed: true` suppresses findings without a fixed version.
    * `fail_on_unknown: true` makes unknown-severity findings violations, subject to `ignore` and
      `only_fixed` like any other finding.
    * `ignore` entries need `id`, `reason` and `expires`. An id matches any alias of a finding
      (a GHSA id matches the same vulnerability reported as a CVE, and vice versa), merged across
      scanners. With `package` the exception applies to that package only.
    * An exception applies up to and including its `expires` date; after that it is expired, is
      reported, and no longer suppresses anything. An exception matching no finding only prints
      a warning.

    Args:
        name: Target name.
        srcs: Image tarballs to scan.
        scanners: Scanners to run, a non-empty subset of ["trivy", "grype"].
        policy: Policy YAML, defaults to the `critical` preset.
        trivy_db: Optional pinned Trivy DB, e.g. `@trivy_db//:db` from `vuln_db.trivy`.
        grype_db: Optional pinned Grype DB, e.g. `@grype_db//:db` from `vuln_db.grype`.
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
        **kwargs,
    )
