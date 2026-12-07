"""Unit tests for the vuln_db checksum validation."""

load("@bazel_skylib//lib:unittest.bzl", "asserts", "unittest")
load("//lib/private:vuln_db.bzl", "sha256_hex")

_HEX = "0a1374c49ff7d19ba620501b73b6316fcac293a89651ed2dd2bd01dcf15c7e3c"

def _sha256_hex_test_impl(ctx):
    env = unittest.begin(ctx)
    asserts.equals(env, _HEX, sha256_hex(_HEX, False))
    asserts.equals(env, _HEX, sha256_hex("sha256:" + _HEX, False))
    asserts.equals(env, _HEX, sha256_hex("sha256:" + _HEX, True))
    asserts.equals(env, None, sha256_hex(_HEX, True))
    asserts.equals(env, None, sha256_hex("", False))
    asserts.equals(env, None, sha256_hex("sha256:", False))
    asserts.equals(env, None, sha256_hex(_HEX[:-1], False))
    asserts.equals(env, None, sha256_hex(_HEX + "0", False))
    asserts.equals(env, None, sha256_hex(_HEX.upper(), False))
    asserts.equals(env, None, sha256_hex(_HEX[:-1] + "g", False))
    asserts.equals(env, None, sha256_hex("sha512:" + _HEX, False))
    return unittest.end(env)

_sha256_hex_test = unittest.make(_sha256_hex_test_impl)

def vuln_db_test_suite(name):
    unittest.suite(name, _sha256_hex_test)
