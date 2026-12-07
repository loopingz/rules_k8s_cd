<!-- Generated with Stardoc: http://skydoc.bazel.build -->

Rule that scans OCI image tarballs with Trivy and/or Grype and gates on a vulnerability policy.

<a id="vuln_test"></a>

## vuln_test

<pre>
load("@rules_k8s_cd//lib:vuln.bzl", "vuln_test")

vuln_test(<a href="#vuln_test-name">name</a>, <a href="#vuln_test-srcs">srcs</a>, <a href="#vuln_test-scanners">scanners</a>, <a href="#vuln_test-policy">policy</a>, <a href="#vuln_test-trivy_db">trivy_db</a>, <a href="#vuln_test-grype_db">grype_db</a>, <a href="#vuln_test-kwargs">**kwargs</a>)
</pre>

Scans image tarballs and fails the test when findings violate the policy.

Without a pinned DB the scanner downloads its vulnerability DB, so the test is tagged
`requires-network` and `external`. With a pinned DB for every selected scanner (see the
`vuln_db` module extension and docs/vuln-db.md) the scan runs offline and the result is cached.

**PARAMETERS**


| Name  | Description | Default Value |
| :------------- | :------------- | :------------- |
| <a id="vuln_test-name"></a>name |  Target name.   |  none |
| <a id="vuln_test-srcs"></a>srcs |  Image tarballs to scan.   |  none |
| <a id="vuln_test-scanners"></a>scanners |  Scanners to run, a non-empty subset of ["trivy", "grype"].   |  `["trivy", "grype"]` |
| <a id="vuln_test-policy"></a>policy |  Policy YAML, defaults to the `critical` preset.   |  `Label("//lib/vuln/policies:critical.yaml")` |
| <a id="vuln_test-trivy_db"></a>trivy_db |  Optional pinned Trivy DB, e.g. `@trivy_db//:db` from `vuln_db.trivy`.   |  `None` |
| <a id="vuln_test-grype_db"></a>grype_db |  Optional pinned Grype DB, e.g. `@grype_db//:db` from `vuln_db.grype`.   |  `None` |
| <a id="vuln_test-kwargs"></a>kwargs |  Additional arguments passed to the rule (tags are extended).   |  none |


<a id="vuln_test_tags"></a>

## vuln_test_tags

<pre>
load("@rules_k8s_cd//lib:vuln.bzl", "vuln_test_tags")

vuln_test_tags(<a href="#vuln_test_tags-scanners">scanners</a>, <a href="#vuln_test_tags-trivy_db">trivy_db</a>, <a href="#vuln_test_tags-grype_db">grype_db</a>, <a href="#vuln_test_tags-tags">tags</a>)
</pre>

Computes the tags of a vuln_test target.

**PARAMETERS**


| Name  | Description | Default Value |
| :------------- | :------------- | :------------- |
| <a id="vuln_test_tags-scanners"></a>scanners |  Selected scanners ("trivy", "grype").   |  none |
| <a id="vuln_test_tags-trivy_db"></a>trivy_db |  Pinned Trivy DB label or None.   |  none |
| <a id="vuln_test_tags-grype_db"></a>grype_db |  Pinned Grype DB label or None.   |  none |
| <a id="vuln_test_tags-tags"></a>tags |  User supplied tags.   |  none |

**RETURNS**

The tags, plus `requires-network` and `external` when a selected scanner has no pinned DB.


