"""Repository rules fetching pinned Trivy and Grype vulnerability databases."""

_TRIVY_DB_LAYER = "application/vnd.aquasec.trivy.db.layer.v1.tar+gzip"
_TRIVY_JAVA_DB_LAYER = "application/vnd.aquasec.trivy.javadb.layer.v1.tar+gzip"

_DB_BUILD = """\
filegroup(
    name = "db",
    srcs = glob({globs}),
    visibility = ["//visibility:public"],
)
"""

def sha256_hex(value, prefix_required):
    """Returns the 64 lowercase hex chars of a `[sha256:]<hex>` checksum, or None when invalid.

    Args:
        value: Checksum string.
        prefix_required: Whether the `sha256:` prefix is mandatory.

    Returns:
        The hex digest, or None.
    """
    if value.startswith("sha256:"):
        value = value[len("sha256:"):]
    elif prefix_required:
        return None
    if len(value) != 64 or [c for c in value.elems() if c not in "0123456789abcdef"]:
        return None
    return value

def _sha256_hex(digest, what):
    hex = sha256_hex(digest, True)
    if not hex:
        fail("vuln_db: %s must be a 'sha256:<64 lowercase hex>' digest, got '%s'" % (what, digest))
    return hex

def _registry_token(rctx, host, repository):
    """Returns an anonymous pull token, or None when the registry does not hand one out."""
    out = "_token_%s.json" % repository.replace("/", "_")
    res = rctx.download(
        url = "https://%s/token?scope=repository:%s:pull" % (host, repository),
        output = out,
        allow_fail = True,
    )
    if not res.success:
        return None
    content = rctx.read(out)
    rctx.delete(out)

    # Some mirrors redirect the token URL to a 200 HTML sign-in page while serving manifests
    # anonymously: anything but a JSON object with a string `token` means "no token".
    decoded = json.decode(content, default = None)
    if type(decoded) != "dict":
        return None
    token = decoded.get("token")
    return token if type(token) == "string" and token else None

def _auth(token, url):
    if not token:
        return {}
    return {url: {"type": "pattern", "pattern": "Bearer <password>", "password": token}}

def _fetch_oci_layer(rctx, registry, name, digest, media_type, output):
    """Downloads the manifest `<registry>/<name>@<digest>` and extracts its `media_type` layer."""
    host, _, path = registry.partition("/")
    repository = "%s/%s" % (path, name) if path else name
    ref = "%s/%s@%s" % (registry, name, digest)
    hint = "The fetch failed or the checksum did not match (the digest may also have been garbage collected upstream): bump it to a current one or point `registry` at a mirror that still holds it."

    token = _registry_token(rctx, host, repository)
    manifest_url = "https://%s/v2/%s/manifests/%s" % (host, repository, digest)
    blob_base = "https://%s/v2/%s/blobs/" % (host, repository)

    manifest_file = "_%s.manifest.json" % name
    res = rctx.download(
        url = manifest_url,
        output = manifest_file,
        sha256 = _sha256_hex(digest, "%s digest" % name),
        headers = {"Accept": "application/vnd.oci.image.manifest.v1+json"},
        auth = _auth(token, manifest_url),
        allow_fail = True,
    )
    if not res.success:
        fail("vuln_db: cannot fetch manifest %s. %s" % (ref, hint))
    manifest = json.decode(rctx.read(manifest_file))
    rctx.delete(manifest_file)

    layers = [layer for layer in manifest.get("layers", []) if layer.get("mediaType") == media_type]
    if len(layers) != 1:
        fail("vuln_db: manifest %s has no single '%s' layer (found %s). %s" % (
            ref,
            media_type,
            [layer.get("mediaType") for layer in manifest.get("layers", [])],
            hint,
        ))
    blob_url = blob_base + layers[0]["digest"]
    res = rctx.download_and_extract(
        url = blob_url,
        output = output,
        sha256 = _sha256_hex(layers[0]["digest"], "%s layer digest" % name),
        type = "tar.gz",
        auth = _auth(token, blob_url),
        allow_fail = True,
    )
    if not res.success:
        fail("vuln_db: cannot fetch layer %s of %s. %s" % (layers[0]["digest"], ref, hint))

def _trivy_db_repo_impl(rctx):
    _fetch_oci_layer(rctx, rctx.attr.registry, "trivy-db", rctx.attr.digest, _TRIVY_DB_LAYER, "db")
    if not rctx.path("db/metadata.json").exists or not rctx.path("db/trivy.db").exists:
        fail("vuln_db: %s/trivy-db@%s does not contain trivy.db and metadata.json" % (rctx.attr.registry, rctx.attr.digest))
    if rctx.attr.java_digest:
        _fetch_oci_layer(rctx, rctx.attr.registry, "trivy-java-db", rctx.attr.java_digest, _TRIVY_JAVA_DB_LAYER, "java-db")
        if not rctx.path("java-db/metadata.json").exists or not rctx.path("java-db/trivy-java.db").exists:
            fail("vuln_db: %s/trivy-java-db@%s does not contain trivy-java.db and metadata.json" % (rctx.attr.registry, rctx.attr.java_digest))
    rctx.file("BUILD.bazel", _DB_BUILD.format(globs = repr(["db/**", "java-db/**"])))

trivy_db_repo = repository_rule(
    implementation = _trivy_db_repo_impl,
    doc = "Fetches a pinned Trivy DB (and optionally Java DB) laid out as a Trivy cache dir.",
    attrs = {
        "digest": attr.string(mandatory = True, doc = "Manifest digest of `<registry>/trivy-db`."),
        "java_digest": attr.string(doc = "Manifest digest of `<registry>/trivy-java-db`."),
        "registry": attr.string(default = "ghcr.io/aquasecurity", doc = "Registry and namespace holding trivy-db."),
    },
)

def _grype_db_repo_impl(rctx):
    path = rctx.attr.path
    if "/" in path or not path.endswith(".tar.zst"):
        fail("vuln_db: grype path must be an archive file name ending in .tar.zst, got '%s'" % path)
    sha256 = sha256_hex(rctx.attr.sha256, False)
    if not sha256:
        fail("vuln_db: grype sha256 must be 64 lowercase hex chars (optionally prefixed by 'sha256:'), got '%s'" % rctx.attr.sha256)
    urls = rctx.attr.urls or ["https://grype.anchore.io/databases/v6/" + path]

    # Kept as an archive: grype refuses a DB dir without import.json (an xxh64 digest of the DB),
    # so vuln_test runs `grype db import` on it at test time.
    res = rctx.download(
        url = urls,
        output = "6/vulnerability-db.tar.zst",  # upstream names contain ":", invalid in labels
        sha256 = sha256,
        allow_fail = True,
    )
    if not res.success:
        fail("vuln_db: cannot fetch grype DB %s from %s. Old archives are removed upstream: bump `path`/`sha256` or add a mirror to `urls`." % (path, urls))
    rctx.file("BUILD.bazel", _DB_BUILD.format(globs = repr(["6/**"])))

grype_db_repo = repository_rule(
    implementation = _grype_db_repo_impl,
    doc = "Fetches a pinned Grype v6 DB archive.",
    attrs = {
        "path": attr.string(mandatory = True, doc = "Archive file name, as in latest.json `path`."),
        "sha256": attr.string(mandatory = True, doc = "SHA-256 of the archive (latest.json `checksum` without `sha256:`)."),
        "urls": attr.string_list(doc = "Download URLs; default `https://grype.anchore.io/databases/v6/<path>`."),
    },
)
