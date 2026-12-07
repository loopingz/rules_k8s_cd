"""Analysis tests for vuln_test pinned DB handling."""

load("@bazel_skylib//lib:unittest.bzl", "analysistest", "asserts")

def _missing_java_db_test_impl(ctx):
    env = analysistest.begin(ctx)
    asserts.expect_failure(env, "has no java-db/metadata.json")
    return analysistest.end(env)

missing_java_db_test = analysistest.make(_missing_java_db_test_impl, expect_failure = True)

def _missing_trivy_db_test_impl(ctx):
    env = analysistest.begin(ctx)
    asserts.expect_failure(env, "trivy_db has no db/metadata.json file")
    return analysistest.end(env)

missing_trivy_db_test = analysistest.make(_missing_trivy_db_test_impl, expect_failure = True)

def _bad_grype_db_test_impl(ctx):
    env = analysistest.begin(ctx)
    asserts.expect_failure(env, "must hold exactly one .tar.zst DB archive")
    return analysistest.end(env)

bad_grype_db_test = analysistest.make(_bad_grype_db_test_impl, expect_failure = True)
