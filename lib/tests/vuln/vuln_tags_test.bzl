"""Unit tests for vuln_test_tags."""

load("@bazel_skylib//lib:unittest.bzl", "asserts", "unittest")
load("//lib:vuln.bzl", "vuln_test_tags")

def _no_db_test_impl(ctx):
    env = unittest.begin(ctx)
    tags = vuln_test_tags(["trivy"], None, None, [])
    asserts.true(env, "requires-network" in tags)
    asserts.true(env, "external" in tags)
    return unittest.end(env)

def _pinned_db_test_impl(ctx):
    env = unittest.begin(ctx)
    tags = vuln_test_tags(["trivy"], "//:db", None, [])
    asserts.false(env, "requires-network" in tags)
    asserts.false(env, "external" in tags)
    return unittest.end(env)

def _partial_db_test_impl(ctx):
    env = unittest.begin(ctx)
    tags = vuln_test_tags(["trivy", "grype"], "//:db", None, [])
    asserts.true(env, "requires-network" in tags)
    asserts.true(env, "external" in tags)
    return unittest.end(env)

def _user_tags_test_impl(ctx):
    env = unittest.begin(ctx)
    tags = vuln_test_tags(["grype"], None, None, ["manual"])
    asserts.true(env, "manual" in tags)
    asserts.true(env, "requires-network" in tags)
    tags = vuln_test_tags(["grype"], None, None, ["external"])
    asserts.equals(env, 1, len([t for t in tags if t == "external"]))
    return unittest.end(env)

_no_db_test = unittest.make(_no_db_test_impl)
_pinned_db_test = unittest.make(_pinned_db_test_impl)
_partial_db_test = unittest.make(_partial_db_test_impl)
_user_tags_test = unittest.make(_user_tags_test_impl)

def vuln_tags_test_suite(name):
    unittest.suite(
        name,
        _no_db_test,
        _pinned_db_test,
        _partial_db_test,
        _user_tags_test,
    )
