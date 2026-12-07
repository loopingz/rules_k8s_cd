# Pinned vulnerability databases (`vuln_db`)

By default `vuln_test` lets Trivy and Grype download their vulnerability database on every run,
so the test is tagged `requires-network` and `external` and is never cached. The `vuln_db`
module extension fetches a **pinned** database once (by digest / sha256, through Bazel's
repository cache) so that `vuln_test` runs offline and its result is cached like any other test.

## MODULE.bazel

```python
bazel_dep(name = "rules_k8s_cd", version = "...")

vuln_db = use_extension("@rules_k8s_cd//lib:extensions.bzl", "vuln_db")
vuln_db.trivy(
    name = "trivy_db",
    digest = "sha256:4cfcc7a0ca8e063600b953054255101b76674d18392b6d98ccc54206fec5d6a0",       # ghcr.io/aquasecurity/trivy-db:2
    java_digest = "sha256:7f0208304bc321bc460df97ac5a6edc8f44822a7730317a171a9a8ebe7400955",  # ghcr.io/aquasecurity/trivy-java-db:1
    # registry = "ghcr.io/aquasecurity",  # or a mirror holding trivy-db / trivy-java-db
)
vuln_db.grype(
    name = "grype_db",
    path = "vulnerability-db_v6.1.10_2026-12-06T00:22:39Z_1796538004.tar.zst",
    sha256 = "0a1374c49ff7d19ba620501b73b6316fcac293a89651ed2dd2bd01dcf15c7e3c",
    # urls = ["https://my-mirror.example.com/grype/vulnerability-db_....tar.zst"],
)
use_repo(vuln_db, "grype_db", "trivy_db")
```

```python
load("@rules_k8s_cd//lib:vuln.bzl", "vuln_test")

vuln_test(
    name = "image_vuln_test",
    srcs = [":image_tarball"],
    trivy_db = "@trivy_db//:db",
    grype_db = "@grype_db//:db",
)
```

When every selected scanner has a pinned DB the target is not tagged `requires-network` /
`external`. The test then runs Trivy with `--skip-db-update --skip-java-db-update --offline-scan`
and Grype with `GRYPE_DB_AUTO_UPDATE=false GRYPE_DB_VALIDATE_AGE=false`.

### Tags

| Tag | Attribute | Meaning |
| :-- | :-- | :-- |
| `trivy` | `name` | Repository name; use `@<name>//:db`. |
| | `digest` | Manifest digest of `<registry>/trivy-db` (tag `2`). |
| | `java_digest` | Manifest digest of `<registry>/trivy-java-db` (tag `1`). See the Java DB note. |
| | `registry` | Registry and namespace, default `ghcr.io/aquasecurity`. |
| `grype` | `name` | Repository name; use `@<name>//:db`. |
| | `path` | Archive name, the `path` field of `latest.json`. |
| | `sha256` | Archive SHA-256, the `checksum` field of `latest.json` (with or without `sha256:`). |
| | `urls` | Download URLs, default `https://grype.anchore.io/databases/v6/<path>`. |

## Getting current pins

Trivy (anonymous pull):

```sh
token=$(curl -s "https://ghcr.io/token?scope=repository:aquasecurity/trivy-db:pull" | jq -r .token)
curl -sI -H "Authorization: Bearer $token" \
  -H "Accept: application/vnd.oci.image.manifest.v1+json" \
  https://ghcr.io/v2/aquasecurity/trivy-db/manifests/2 | grep -i docker-content-digest
# same with trivy-java-db and tag 1 for java_digest
# or: crane digest ghcr.io/aquasecurity/trivy-db:2
```

Grype:

```sh
curl -s https://grype.anchore.io/databases/v6/latest.json   # -> path, checksum
```

## Retention warning: mirror what you pin

Upstream does not keep old databases forever. `trivy-db` and `trivy-java-db` are republished
every few hours and old manifests are garbage collected; Grype keeps dated archives for a limited
time. A pin is reproducible only while it is in Bazel's repository cache (`--repository_cache`)
or upstream. For CI that must rebuild old commits, mirror the artifacts and point the extension
at the mirror:

- Trivy: copy the artifacts to your registry, keeping digests
  (`crane copy ghcr.io/aquasecurity/trivy-db@sha256:... my.registry/aquasec/trivy-db:pinned`, same
  for `trivy-java-db`) and set `registry = "my.registry/aquasec"`. The registry must serve
  `https://<host>/v2/...`; an anonymous token is requested from `https://<host>/token` and skipped
  when that endpoint is unavailable.
- Grype: upload the `.tar.zst` anywhere and list it in `urls`.

A fetch that fails (404, missing layer, checksum mismatch) fails the build with a message naming
the digest; bump the pin or fix the mirror.

A mirror's token endpoint may answer with something other than a JSON token (for example an HTML
sign-in page while manifests are served anonymously); that is treated as "no token" and the
manifest is requested anonymously.

## Producing a DB yourself

`trivy_db` / `grype_db` accept any label, not only the extension's repos:

- Trivy: files laid out as a Trivy cache dir, `db/trivy.db`, `db/metadata.json`,
  `java-db/trivy-java.db`, `java-db/metadata.json`, e.g. produced with
  `trivy image --download-db-only --cache-dir X && trivy image --download-java-db-only --cache-dir X`.
- Grype: either one v6 `.tar.zst` archive (imported with `grype db import` at test time), or a
  Grype cache dir `6/vulnerability.db` + `6/import.json`, e.g. produced with
  `GRYPE_DB_CACHE_DIR=X grype db update`, which is used as is (faster: no import).

## Java DB note

Trivy (0.77) opens its Java DB while analysing every image, even one without any JAR, and with
`--skip-java-db-update` it fails when no Java DB is present. `vuln_test` therefore requires
`java-db/metadata.json` in `trivy_db` and fails at analysis time otherwise: set `java_digest`.
The Java DB is ~1 GB compressed, ~1.6 GB extracted.

## Costs

- Fetch (once per pin, cached in the repository cache): Trivy DB ~150 MB, Java DB ~1 GB,
  Grype ~220 MB.
- Grype refuses a DB dir without `import.json` (an xxh64 digest of the DB), so a pinned archive
  is imported into `$TEST_TMPDIR` on each test run: about 50 s and ~3.7 GB of temporary disk.
  Since the result is cached, this is paid only when the test reruns.
- Every pinned-Grype `vuln_test` target imports the DB itself: each uncached run costs ~50 s and
  ~3.7 GB of temporary disk, so N images in N targets mean N imports. A shared import action is a
  possible follow-up.
- With a pinned DB Trivy runs with `--offline-scan`: JARs without `pom.properties` are not looked
  up in Maven Central, so some Java findings can be missed compared with a live scan.

## Expiring exceptions

A pinned-mode result is cached. A policy exception that passes its `expires` date does not fail
the test until something else (image, policy, DB pin) invalidates the cache. Live mode (no DB)
is never cached and enforces expiry on every run.

## Renovate

Trivy pins can be bumped by Renovate's docker datasource with a regex manager (suggested, not
configured in this repository):

```json5
{
  customType: 'regex',
  managerFilePatterns: ['/^MODULE\\.bazel$/'],
  matchStrings: [
    '# renovate: depName=(?<depName>\\S+) currentValue=(?<currentValue>\\S+)\\s+\\w*digest = "(?<currentDigest>sha256:[a-f0-9]{64})"',
  ],
  datasourceTemplate: 'docker',
}
```

```python
vuln_db.trivy(
    name = "trivy_db",
    # renovate: depName=ghcr.io/aquasecurity/trivy-db currentValue=2
    digest = "sha256:...",
    # renovate: depName=ghcr.io/aquasecurity/trivy-java-db currentValue=1
    java_digest = "sha256:...",
)
```

Grype archives have no built-in Renovate datasource, but a `customDatasources` entry can read
`latest.json` (`path` and `checksum`), paired with a second regex manager:

```json5
{
  customDatasources: {
    'grype-db': {
      defaultRegistryUrlTemplate: 'https://grype.anchore.io/databases/v6/latest.json',
      format: 'json',
      transformTemplates: ['{"releases": [{"version": path, "newDigest": checksum}]}'],
    },
  },
}
```

```json5
{
  customType: 'regex',
  managerFilePatterns: ['/^MODULE\\.bazel$/'],
  matchStrings: [
    '# renovate: datasource=custom\\.grype-db depName=grype-db\\s+path = "(?<currentValue>[^"]+)",\\s+sha256 = "(?<currentDigest>sha256:[a-f0-9]{64})"',
  ],
  datasourceTemplate: 'custom.grype-db',
}
```

```python
vuln_db.grype(
    name = "grype_db",
    # renovate: datasource=custom.grype-db depName=grype-db
    path = "vulnerability-db_v6....tar.zst",
    sha256 = "sha256:...",
)
```

The datasource yields `checksum` as `sha256:<hex>`, so this manager writes the prefixed form (the
extension accepts both); pins written without the prefix will not match the regex above. Both
Grype snippets, like the Trivy one, are suggestions and have not been validated against a live
Renovate.

Alternatively, or for both databases at once, run the updater from a scheduled job:

```sh
bazel run @rules_k8s_cd//lib:vuln_db_update             # edits $BUILD_WORKSPACE_DIRECTORY/MODULE.bazel
bazel run @rules_k8s_cd//lib:vuln_db_update -- --module path/to/MODULE.bazel
```

A `vuln_db.trivy(...)` without a `digest = "..."` line, or a `vuln_db.grype(...)` without
`path = "..."` / `sha256 = "..."` (double-quoted, one per line), makes the tool fail naming the
call and attribute instead of silently doing nothing. A `vuln_db.grype(...)` that sets `urls`
(a mirror) is skipped with a warning on stderr: the new archive (name and checksum from
`latest.json`) must be mirrored first and `path` / `sha256` updated manually.

It rewrites only `digest` / `java_digest` in `vuln_db.trivy(...)` and `path` / `sha256` in
`vuln_db.grype(...)` (keeping comments, the `sha256:` prefix form and everything else). Each
`vuln_db.trivy(...)` call is looked up against its own `registry` (default
`ghcr.io/aquasecurity`) and gets its own result; `java_digest` is left alone when it is not set.
The registry token flow assumes a ghcr-style `https://<host>/token?scope=repository:<repo>:pull`
endpoint, the same assumption the repository rule in `lib/private/vuln_db.bzl` makes. A relative
`--module` is resolved against `BUILD_WORKSPACE_DIRECTORY` under `bazel run`.

How often to bump is up to the consuming repository: the schedule belongs to its Renovate or CI
configuration, not to these rules.
