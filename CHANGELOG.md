# Changelog

## 5.1.1 (2026-12-23)

### Bug Fixes

- **deps:** update kubectl (#456) ([e6c9a53](https://github.com/loopingz/rules_k8s_cd/commit/e6c9a53368dddc37ad7ca26de7adc02b206a930b))
- **deps:** update dependency grype to v0.124.0 (#458) ([92f6ea2](https://github.com/loopingz/rules_k8s_cd/commit/92f6ea250ef4737c6e5edf3b882edada2f1068b4))

### Other

- **deps:** update nginx docker digest to d7651a0 (#459) ([5a08bae](https://github.com/loopingz/rules_k8s_cd/commit/5a08bae9018528b5e24cbcd18a46e1c27162d3d5))
- **deps:** update dependency package_metadata to v0.0.16 (#457) ([87989f7](https://github.com/loopingz/rules_k8s_cd/commit/87989f760a8ca07b1a7af3c7b12c92578e845fc5))
- **deps:** update dependency bazel to v9.4.0 (#460) ([e307226](https://github.com/loopingz/rules_k8s_cd/commit/e30722658a5af6fc018e253e2cb4331e29851a54))

## 5.1.0 (2026-12-15)

### Features

- **vuln:** vuln_test policy gate with Trivy/Grype and pinned vuln DBs (#450) ([bb3ce6b](https://github.com/loopingz/rules_k8s_cd/commit/bb3ce6b5e37c976014c39c42b7a17272e88095a1))

### Bug Fixes

- **deps:** update dependency gazelle to v0.55.0 (#454) ([e5ab193](https://github.com/loopingz/rules_k8s_cd/commit/e5ab193df141b39ea5c848b60dc76b30b3049f8f))
- **deps:** update dependency buildtools to v10.3.0 (#453) ([9f0240e](https://github.com/loopingz/rules_k8s_cd/commit/9f0240eee745b091c5dbebcc64ca81d96da93139))
- **deps:** update dependency trivy to v0.77.0 (#448) ([ca4807c](https://github.com/loopingz/rules_k8s_cd/commit/ca4807c949c5deacc33cea12ee81673fdc8049ec))

### Other

- **deps:** update dependency rules_go to v0.66.0 (#455) ([895282b](https://github.com/loopingz/rules_k8s_cd/commit/895282bb1a810f868cb0ab41be304af47bbb78fd))
- **deps:** update kubectl (#451) ([5cef994](https://github.com/loopingz/rules_k8s_cd/commit/5cef994f39dba4af33278b734fb3fcbfc7ae70cb))
- **deps:** update nginx docker digest to de707b1 (#452) ([7d5adf2](https://github.com/loopingz/rules_k8s_cd/commit/7d5adf27528b613f356f7623ef990117378a56c1))
- **deps:** update nginx docker digest to 6a3df73 (#446) ([059adcd](https://github.com/loopingz/rules_k8s_cd/commit/059adcd5ebb6c6a84d6b483292ec497542b79ff6))
- **deps:** update kubectl (#447) ([a9d7519](https://github.com/loopingz/rules_k8s_cd/commit/a9d7519c4b96d78b84802ed24ee3d788df343a88))

## 5.0.0 (2026-11-24)

### Breaking Changes

- **stamp:** volatile git keys, so a new commit reruns no stamped action (#443) ([a0549b1](https://github.com/loopingz/rules_k8s_cd/commit/a0549b182c517c407dc853254567159dc121efdb))

### Features

- **change_report:** scope edits of included *.MODULE.bazel files like MODULE.bazel (#434) ([6a54772](https://github.com/loopingz/rules_k8s_cd/commit/6a547727a5f0f050ef280f3ad5dba2c6fb033789))
- **release:** \--draft opens the release PRs as drafts (#431) ([c682d25](https://github.com/loopingz/rules_k8s_cd/commit/c682d2573babaa0d88a6d4cd3e2c687b3f4d4404))

### Bug Fixes

- **kyverno:** ship the presets as ValidatingPolicy, since Kyverno 1.20 dropped ClusterPolicy (#445) ([07551c4](https://github.com/loopingz/rules_k8s_cd/commit/07551c4e32ec3b1ca59a1d78249528f28e1ac953))
- **deps:** update dependency rules_shell to v0.10.0 (#442) ([7e00380](https://github.com/loopingz/rules_k8s_cd/commit/7e00380f7c79782690a610d9d95048440aac8f1b))
- **deps:** update dependency grype to v0.122.1 (#437) ([4f0c9b9](https://github.com/loopingz/rules_k8s_cd/commit/4f0c9b946680143be5a12ce1b8738f1b520ffe8f))
- **deps:** update dependency trivy to v0.76.2 (#438) ([4c2a325](https://github.com/loopingz/rules_k8s_cd/commit/4c2a3254156ed2ba92fbb2523a8b93f5822a2c37))

### Other

- **deps:** update nginx docker digest to c35c59a (#444) ([1228f38](https://github.com/loopingz/rules_k8s_cd/commit/1228f3878a43486f6a1d5b94b1e59e20cd4d9fa1))
- **deps:** update dependency rules_oci to v2.3.5 (#441) ([dc63be7](https://github.com/loopingz/rules_k8s_cd/commit/dc63be72fa5738dd6e33185c5424445e1afea8b3))
- **deps:** update dependency kyverno to v1.20.0 (#440) ([4594c1b](https://github.com/loopingz/rules_k8s_cd/commit/4594c1b6007f064c6fb245b4847debfca56027e2))
- **deps:** update dependency bazel to v9.3.3 (#436) ([fae162d](https://github.com/loopingz/rules_k8s_cd/commit/fae162da007d8f194296fda0d292ee2ae8be411d))
- **deps:** update dependency package_metadata to v0.0.15 (#433) ([5eaaaca](https://github.com/loopingz/rules_k8s_cd/commit/5eaaaca980815ddaa77bd57d2559f12be3f789a5))
- **deps:** update nginx docker digest to 84f7876 (#435) ([77f3bff](https://github.com/loopingz/rules_k8s_cd/commit/77f3bff45fa9f2df08e9e3f5e6e0a67cdde10126))

## 4.4.0 (2026-10-31)

### Features

- **release:** leave unchanged release PRs alone (#424) ([a482748](https://github.com/loopingz/rules_k8s_cd/commit/a48274837ad77a3f88fe66d8bf6cb1fdb74f3cd8))

### Bug Fixes

- **deps:** update dependency buildtools to v10.2.0 (#427) ([fb1fe87](https://github.com/loopingz/rules_k8s_cd/commit/fb1fe87cb61b8f1bd2ba5dd23fcc504118fbaa86))

### Other

- **deps:** update nginx docker digest to 5ab5b0b (#426) ([8eddb70](https://github.com/loopingz/rules_k8s_cd/commit/8eddb7066c4b7526badb34a56a21ec7ca9e9954f))
- **deps:** update kubectl (#428) ([e3b86ef](https://github.com/loopingz/rules_k8s_cd/commit/e3b86ef8e9fd8018ce9aa281b373704e732a2afd))

## 4.3.0 (2026-10-27)

### Features

- .release-ignore file and Release-Ignore trailer to ignore commits per component (#421) ([97c5e79](https://github.com/loopingz/rules_k8s_cd/commit/97c5e79e6ad004c9d15b28402dc4ab4871dcef85))
- **release:** component attribute for a name other than the target's (#417) ([0fcbe23](https://github.com/loopingz/rules_k8s_cd/commit/0fcbe23013596142421120bcac7e97d7e2eb13ea))

### Bug Fixes

- **kyverno:** update the CLI to v1.19.2 and fix its Renovate updates (#422) ([8d8f483](https://github.com/loopingz/rules_k8s_cd/commit/8d8f483d33f9214097f77f36f3915a192ab33381))
- **change_report:** attribute MODULE.bazel, .bazelignore and BUILD edits by statement (#420) ([b93c61d](https://github.com/loopingz/rules_k8s_cd/commit/b93c61d873fd5d05f2e0f4ab5a35d2766fd0c68b))
- **change_report:** attribute unmapped dependency files and added files by package (#415) ([3164ee7](https://github.com/loopingz/rules_k8s_cd/commit/3164ee72560cbbfc129fdcef8e742e68927ddd87))

### Other

- **deps:** update dependency rules_shell to v0.8.0 (#418) ([64edc23](https://github.com/loopingz/rules_k8s_cd/commit/64edc23aec49e5281cd1bb0f7d00d6a4fc9f2de8))

## 4.2.0 (2026-10-24)

### Features

- add a Bazel-aware release tool and replace release-please (#412) ([fb062db](https://github.com/loopingz/rules_k8s_cd/commit/fb062dbaff07b492c68157bb5eff3a900069c29c))
- add change_report to detect changed Bazel targets and build gitops changelogs (#410) ([de9755a](https://github.com/loopingz/rules_k8s_cd/commit/de9755ae94fcdc754cc7fa054d27e4329aa99a01))

## [4.1.0](https://github.com/loopingz/rules_k8s_cd/compare/v4.0.3...v4.1.0) (2026-10-23)


### Features

* render Helm charts with resource exclusions ([#408](https://github.com/loopingz/rules_k8s_cd/issues/408)) ([bd72bb3](https://github.com/loopingz/rules_k8s_cd/commit/bd72bb317bbfe72e52fa2d13259a08a33b765bee))


### Bug Fixes

* **deps:** update dependency trivy to v0.76.1 ([#404](https://github.com/loopingz/rules_k8s_cd/issues/404)) ([2e8872b](https://github.com/loopingz/rules_k8s_cd/commit/2e8872bbb9e5652d17c4516eef2795a50e9978c9))

## [4.0.3](https://github.com/loopingz/rules_k8s_cd/compare/v4.0.2...v4.0.3) (2026-10-20)


### Bug Fixes

* **deps:** update dependency grype to v0.120.1 ([#394](https://github.com/loopingz/rules_k8s_cd/issues/394)) ([c28c416](https://github.com/loopingz/rules_k8s_cd/commit/c28c4160c59bc6ee9656a6045cc8c77ecce2183f))
* **deps:** update dependency trivy to v0.76.0 ([#398](https://github.com/loopingz/rules_k8s_cd/issues/398)) ([a72ed0c](https://github.com/loopingz/rules_k8s_cd/commit/a72ed0c7816241c036bb560a76f219b91250395b))

## [4.0.2](https://github.com/loopingz/rules_k8s_cd/compare/v4.0.1...v4.0.2) (2026-10-06)


### Bug Fixes

* **deps:** update dependency rules_go to v0.64.1 ([#390](https://github.com/loopingz/rules_k8s_cd/issues/390)) ([d04513a](https://github.com/loopingz/rules_k8s_cd/commit/d04513a2e2b23f3c533f92ce87ffc9935af2e30a))
* **deps:** update dependency trivy to v0.75.0 ([#391](https://github.com/loopingz/rules_k8s_cd/issues/391)) ([955aa90](https://github.com/loopingz/rules_k8s_cd/commit/955aa90ce2b2629c8a5ec0cd689ef269ef716e09))

## [4.0.1](https://github.com/loopingz/rules_k8s_cd/compare/v4.0.0...v4.0.1) (2026-09-17)


### Bug Fixes

* allow multiple kustomization_injector targets per package ([#384](https://github.com/loopingz/rules_k8s_cd/issues/384)) ([2f1d635](https://github.com/loopingz/rules_k8s_cd/commit/2f1d635dc8f81d0a6788ba574af9f84a910116ea))
* **deps:** update dependencies ([4159adc](https://github.com/loopingz/rules_k8s_cd/commit/4159adc5060ac77a9ccb6d0219c349119a0bae64))

## [4.0.0](https://github.com/loopingz/rules_k8s_cd/compare/v3.1.1...v4.0.0) (2026-05-27)


### ⚠ BREAKING CHANGES

* **deps:** the version attribute is no longer accepted on the trivy, grype, dive, kyverno and buildifier toolchain tag classes. Remove any version="..." argument from these calls in MODULE.bazel; it was previously ignored.

### Features

* **deps:** remove attr version for binaries ([7063f4d](https://github.com/loopingz/rules_k8s_cd/commit/7063f4dd3aeb172a330177a997c79d63361ef556))


### Bug Fixes

* **deps:** update dependency aspect_rules_js to v3.1.2 ([#365](https://github.com/loopingz/rules_k8s_cd/issues/365)) ([dd80859](https://github.com/loopingz/rules_k8s_cd/commit/dd8085935388a38d621eeffbf6808f298aa19bdc))
* **deps:** update dependency bazel to v9.1.0 ([#360](https://github.com/loopingz/rules_k8s_cd/issues/360)) ([fe26826](https://github.com/loopingz/rules_k8s_cd/commit/fe268263db493302e549e619a540c2509ce5f7ef))
* **deps:** update dependency grype to v0.112.0 ([#362](https://github.com/loopingz/rules_k8s_cd/issues/362)) ([583a2dc](https://github.com/loopingz/rules_k8s_cd/commit/583a2dca26a183299ebc353439d02c065ade0649))
* **deps:** update dependency package_metadata to v0.0.10 ([#363](https://github.com/loopingz/rules_k8s_cd/issues/363)) ([84b6b58](https://github.com/loopingz/rules_k8s_cd/commit/84b6b581bf7dc0042a7c450f4ebf2a8c272d44ba))
* **deps:** update dependency platforms to v1.1.0 ([#364](https://github.com/loopingz/rules_k8s_cd/issues/364)) ([3507cdf](https://github.com/loopingz/rules_k8s_cd/commit/3507cdfc51ae5c706a349213e409ef55a3dd3adf))
* **deps:** update kubectl ([#358](https://github.com/loopingz/rules_k8s_cd/issues/358)) ([9b81de5](https://github.com/loopingz/rules_k8s_cd/commit/9b81de575fb56bc52ceee203bf71ae8afe54fc53))
* **deps:** update nginx docker digest to 5aca995 ([#361](https://github.com/loopingz/rules_k8s_cd/issues/361)) ([dbd7e4d](https://github.com/loopingz/rules_k8s_cd/commit/dbd7e4dc66e31160894fc8d74abc719c80c7c459))

## [3.1.1](https://github.com/loopingz/rules_k8s_cd/compare/v3.1.0...v3.1.1) (2026-04-12)


### Bug Fixes

* add package_metadata dep and fix oci_push_info crane cfg ([9d0d52f](https://github.com/loopingz/rules_k8s_cd/commit/9d0d52fad572e22f8ba92a648321b83eb23008e2))

## [3.1.0](https://github.com/loopingz/rules_k8s_cd/compare/v3.0.4...v3.1.0) (2026-03-29)


### Features

* add buildifier as a toolchain ([6404583](https://github.com/loopingz/rules_k8s_cd/commit/640458378ac8d5cbba5124976979cf4da01cab0c))
* kyverno presets, buildifier toolchain, and CI fixes ([#349](https://github.com/loopingz/rules_k8s_cd/issues/349)) ([eca6db4](https://github.com/loopingz/rules_k8s_cd/commit/eca6db47991d2cde7b3abbda3168822803e79f55))


### Bug Fixes

* **ci:** use buildifier --mode=check instead of --lint=warn ([824f6b8](https://github.com/loopingz/rules_k8s_cd/commit/824f6b8b597624f6e4d0b0264cfcacb8bd2d4709))
* remove debug print, dead code, and fix copy-paste docstrings ([867f0e4](https://github.com/loopingz/rules_k8s_cd/commit/867f0e4fcbb5c35690cc96f2341f30b628d6c070))
* remove stale clair references from lib/BUILD and pin buildifier version ([b256043](https://github.com/loopingz/rules_k8s_cd/commit/b256043afc474d318951fbe47f693d85b74389e0))
* remove stale clair_toolchain target and add factory bzl_library entries ([82d2de4](https://github.com/loopingz/rules_k8s_cd/commit/82d2de4e0445f8c13dcdd9caddf7733e7c6f404b))
* resolve unsafe type assertions and variable shadowing in Go code ([cc547f3](https://github.com/loopingz/rules_k8s_cd/commit/cc547f3f0c6454b540337d8acf245e875ead394b))
* trivy URL swap, stardoc generation, kyverno examples ([#350](https://github.com/loopingz/rules_k8s_cd/issues/350)) ([c305f12](https://github.com/loopingz/rules_k8s_cd/commit/c305f1216d4e0e59811b94d88ae53754b9f4cdf5))

## [3.0.4](https://github.com/loopingz/rules_k8s_cd/compare/v3.0.3...v3.0.4) (2026-03-21)


### Bug Fixes

* **deps:** update dependency grype to v0.110.0 ([#336](https://github.com/loopingz/rules_k8s_cd/issues/336)) ([fdb0710](https://github.com/loopingz/rules_k8s_cd/commit/fdb07106a37f65650932dc96cddd1a0e2470f39a))
* **deps:** update dependency rules_oci to v2.3.0 ([#340](https://github.com/loopingz/rules_k8s_cd/issues/340)) ([d3168c8](https://github.com/loopingz/rules_k8s_cd/commit/d3168c8558f8ba18c2aa0b5a2b96db7579b110e5))
* **deps:** update kubectl ([#341](https://github.com/loopingz/rules_k8s_cd/issues/341)) ([4bf2d9f](https://github.com/loopingz/rules_k8s_cd/commit/4bf2d9fc0eff4b7b352a597093510eb0107f95c4))

## [3.0.3](https://github.com/loopingz/rules_k8s_cd/compare/v3.0.2...v3.0.3) (2026-03-05)


### Bug Fixes

* cross-platform build ([478236a](https://github.com/loopingz/rules_k8s_cd/commit/478236a0cffa1035d3af31149b31f107829b658b))
* **deps:** update kubectl ([#328](https://github.com/loopingz/rules_k8s_cd/issues/328)) ([b6b493e](https://github.com/loopingz/rules_k8s_cd/commit/b6b493eb1d62323658f36c314845ec6c87e8fee0))
* kubectl toolchain fix and its update script ([6d9523f](https://github.com/loopingz/rules_k8s_cd/commit/6d9523ff08111365a60e340108780ee163181a73))

## [3.0.2](https://github.com/loopingz/rules_k8s_cd/compare/v3.0.1...v3.0.2) (2026-02-20)


### Bug Fixes

* runtools ([7c3a398](https://github.com/loopingz/rules_k8s_cd/commit/7c3a398bed0ffe6813cd4c47f875eba0a135a0de))

## [3.0.1](https://github.com/loopingz/rules_k8s_cd/compare/v3.0.0...v3.0.1) (2026-01-30)


### Bug Fixes

* **deps:** update dependency grype to v0.107.0 ([#324](https://github.com/loopingz/rules_k8s_cd/issues/324)) ([24c8cf8](https://github.com/loopingz/rules_k8s_cd/commit/24c8cf860bf2647a7d4753e103707bc5bcb8c440))
* revert rules_oci 2.2.7 ([37d4fe4](https://github.com/loopingz/rules_k8s_cd/commit/37d4fe4e1dbb3399e6137d4778c7ade13042e153))
* update kubectl and kubectl updater script ([2bd2791](https://github.com/loopingz/rules_k8s_cd/commit/2bd27917026d25ebe2e28eacd5e615ab6a76791b))
* update to latest version ([33be495](https://github.com/loopingz/rules_k8s_cd/commit/33be495a69b6b10f88f7105a8a31f90258805dd4))

## [3.0.0](https://github.com/loopingz/rules_k8s_cd/compare/v2.0.10...v3.0.0) (2025-12-06)


### ⚠ BREAKING CHANGES

* add trivy and kyberno and move to bazel8 ([#291](https://github.com/loopingz/rules_k8s_cd/issues/291))

### Features

* add oci extension ([b374500](https://github.com/loopingz/rules_k8s_cd/commit/b3745008705e6be55c7e404ebd5fdca27a2f0b25))
* add trivy and kyberno and move to bazel8 ([#291](https://github.com/loopingz/rules_k8s_cd/issues/291)) ([2376f01](https://github.com/loopingz/rules_k8s_cd/commit/2376f01c6f64566b8e4ae90307a80495bb6e2267))


### Bug Fixes

* add default alias ([c49ea25](https://github.com/loopingz/rules_k8s_cd/commit/c49ea25f6aa10c7f73a4a8ca9162d1a266f1222b))
* add export for all architectures on oci_pull ([621125d](https://github.com/loopingz/rules_k8s_cd/commit/621125db9400ee43e86635d67ebad22343852a1e))
* **deps:** update dependency grype to v0.104.1 ([#305](https://github.com/loopingz/rules_k8s_cd/issues/305)) ([4ecab30](https://github.com/loopingz/rules_k8s_cd/commit/4ecab3090b7063f3bba3f994dfcb91590f2a1674))
* **deps:** update dependency trivy to v0.67.0 ([#296](https://github.com/loopingz/rules_k8s_cd/issues/296)) ([4ad3d1d](https://github.com/loopingz/rules_k8s_cd/commit/4ad3d1dcdea7e3b7374eee1d5af2f802b946b887))
* **deps:** update dependency trivy to v0.68.1 ([#311](https://github.com/loopingz/rules_k8s_cd/issues/311)) ([308b448](https://github.com/loopingz/rules_k8s_cd/commit/308b4488d2fbb73ce17f18098559e1495ea5f32f))
* kubectl path ([70a9b59](https://github.com/loopingz/rules_k8s_cd/commit/70a9b5911a20a1b9bbb727aef4fd3cf8f8bae8dd))
* kubectl_export path ([395b1fa](https://github.com/loopingz/rules_k8s_cd/commit/395b1fa2b5bb63609fe7aff8a12c9842d2b11af4))

## [2.0.10](https://github.com/loopingz/rules_k8s_cd/compare/v2.0.9...v2.0.10) (2025-08-24)


### Bug Fixes

* **deps:** update dependency gazelle to v0.45.0 ([#278](https://github.com/loopingz/rules_k8s_cd/issues/278)) ([23b10d0](https://github.com/loopingz/rules_k8s_cd/commit/23b10d0ce6291eb09b7cd9865107c3898f98c6bb))

## [2.0.9](https://github.com/loopingz/rules_k8s_cd/compare/v2.0.8...v2.0.9) (2025-08-04)


### Bug Fixes

* **deps:** update dependency grype to v0.97.1 ([#274](https://github.com/loopingz/rules_k8s_cd/issues/274)) ([a0ffede](https://github.com/loopingz/rules_k8s_cd/commit/a0ffedeef35f851cea4d2da5a22966e1c6e0f8ac))

## [2.0.8](https://github.com/loopingz/rules_k8s_cd/compare/v2.0.7...v2.0.8) (2025-07-13)


### Bug Fixes

* use yq raw for digest export ([10461d3](https://github.com/loopingz/rules_k8s_cd/commit/10461d375ce3c4a8864300f4f0553f79da25185e))

## [2.0.7](https://github.com/loopingz/rules_k8s_cd/compare/v2.0.6...v2.0.7) (2025-06-28)


### Bug Fixes

* **deps:** update dependency gazelle to v0.44.0 ([#265](https://github.com/loopingz/rules_k8s_cd/issues/265)) ([01fc35e](https://github.com/loopingz/rules_k8s_cd/commit/01fc35ede0987968a6ed6b9e6ac53723bd507795))
* **deps:** update dependency rules_go to v0.55.1 ([#264](https://github.com/loopingz/rules_k8s_cd/issues/264)) ([e72440f](https://github.com/loopingz/rules_k8s_cd/commit/e72440fa82ec2efcaf5d51795946e9f1d8742841))

## [2.0.6](https://github.com/loopingz/rules_k8s_cd/compare/v2.0.5...v2.0.6) (2025-05-14)


### Bug Fixes

* **deps:** update dependency bazel to v7.6.1 ([#246](https://github.com/loopingz/rules_k8s_cd/issues/246)) ([05bfcb7](https://github.com/loopingz/rules_k8s_cd/commit/05bfcb7d2493c8a41926b35dba528839652f57a1))
* **deps:** update dependency gazelle to v0.43.0 ([#251](https://github.com/loopingz/rules_k8s_cd/issues/251)) ([51191c4](https://github.com/loopingz/rules_k8s_cd/commit/51191c4552dfcd45fd366e3d686a08a4252fbd5a))
* **deps:** update dependency grype to v0.91.2 ([#254](https://github.com/loopingz/rules_k8s_cd/issues/254)) ([8673b7c](https://github.com/loopingz/rules_k8s_cd/commit/8673b7c1ec830ba6b737860de9b32d4cf2d2f531))

## [2.0.5](https://github.com/loopingz/rules_k8s_cd/compare/v2.0.4...v2.0.5) (2025-03-22)


### Bug Fixes

* **deps:** update dependency bazel to v7.5.0 ([#239](https://github.com/loopingz/rules_k8s_cd/issues/239)) ([08d9ef9](https://github.com/loopingz/rules_k8s_cd/commit/08d9ef99ea784c3a2874970a1580bc85bd1aca95))
* **deps:** update dependency grype to v0.87.0 ([#237](https://github.com/loopingz/rules_k8s_cd/issues/237)) ([cae4e55](https://github.com/loopingz/rules_k8s_cd/commit/cae4e55c57a8423d92b3e59314964057e06b0dde))

## [2.0.4](https://github.com/loopingz/rules_k8s_cd/compare/v2.0.3...v2.0.4) (2024-12-19)


### Bug Fixes

* **deps:** update dependency aspect_bazel_lib to v2.10.0 ([#228](https://github.com/loopingz/rules_k8s_cd/issues/228)) ([1ce7383](https://github.com/loopingz/rules_k8s_cd/commit/1ce73837b3f328aab8f4350b5010fdd8c1a9f2a4))
* **deps:** update dependency grype to v0.86.1 ([#224](https://github.com/loopingz/rules_k8s_cd/issues/224)) ([f6b8442](https://github.com/loopingz/rules_k8s_cd/commit/f6b844299f6f71e2695680b50933b7e6da8dbf35))

## [2.0.3](https://github.com/loopingz/rules_k8s_cd/compare/v2.0.2...v2.0.3) (2024-11-06)


### Bug Fixes

* **deps:** update dependency bazel to v7.4.0 ([#219](https://github.com/loopingz/rules_k8s_cd/issues/219)) ([1a85937](https://github.com/loopingz/rules_k8s_cd/commit/1a85937446ff16c225ef4115c0ff3f5cf34c6f31))
* **deps:** update dependency grype to v0.84.0 ([#218](https://github.com/loopingz/rules_k8s_cd/issues/218)) ([482231b](https://github.com/loopingz/rules_k8s_cd/commit/482231b0cd6be9991db7f44d466c8795df27dfc2))

## [2.0.2](https://github.com/loopingz/rules_k8s_cd/compare/v2.0.1...v2.0.2) (2024-10-17)


### Bug Fixes

* **deps:** update dependency bazel to v7.3.2 ([#212](https://github.com/loopingz/rules_k8s_cd/issues/212)) ([fa683c8](https://github.com/loopingz/rules_k8s_cd/commit/fa683c8d29030ae124d5723efbb1c7a86f727213))
* **deps:** update dependency gazelle to v0.39.1 ([#213](https://github.com/loopingz/rules_k8s_cd/issues/213)) ([c1a930b](https://github.com/loopingz/rules_k8s_cd/commit/c1a930bde0e6143c87f7532828212118cf6d3fa2))
* **deps:** update dependency grype to v0.82.1 ([#208](https://github.com/loopingz/rules_k8s_cd/issues/208)) ([7e8b70c](https://github.com/loopingz/rules_k8s_cd/commit/7e8b70cfd6dc5a2bc16b80130c5ab4b581132335))

## [2.0.1](https://github.com/loopingz/rules_k8s_cd/compare/v2.0.0...v2.0.1) (2024-09-25)


### Bug Fixes

* **deps:** update dependency grype to v0.80.1 ([#204](https://github.com/loopingz/rules_k8s_cd/issues/204)) ([aa98c07](https://github.com/loopingz/rules_k8s_cd/commit/aa98c076b453f2287d05fba3c78f4438696d90d5))
* **deps:** update dependency grype to v0.80.2 ([#207](https://github.com/loopingz/rules_k8s_cd/issues/207)) ([299cb4f](https://github.com/loopingz/rules_k8s_cd/commit/299cb4f5e49500cbc3ab2bc7f14683778162a825))
* **deps:** update dependency rules_go to v0.50.1 ([#201](https://github.com/loopingz/rules_k8s_cd/issues/201)) ([3ec25f3](https://github.com/loopingz/rules_k8s_cd/commit/3ec25f30258205d3ef270a73816118f15e04641f))
* **deps:** update nginx docker digest to 88a0a06 ([#200](https://github.com/loopingz/rules_k8s_cd/issues/200)) ([09ddcbf](https://github.com/loopingz/rules_k8s_cd/commit/09ddcbfcf2c5f0e2657d294f59baad185cfca486))

## [2.0.0](https://github.com/loopingz/rules_k8s_cd/compare/v1.5.19...v2.0.0) (2024-09-03)


### ⚠ BREAKING CHANGES

* move template argument to out for kustomize_gitops
* moving all bzl into lib folder
* move to toolchain

### Features

* add dive rule ([b2104b6](https://github.com/loopingz/rules_k8s_cd/commit/b2104b6bc1492e5d642bea961c5a940fe57407c6))
* add tar_filter rule ([d107495](https://github.com/loopingz/rules_k8s_cd/commit/d1074953f367698356d4d07ee94266f61a391f69))
* move to toolchain ([a8f4201](https://github.com/loopingz/rules_k8s_cd/commit/a8f4201e23850b92e0593bc7bc51347a5e0c9206))
* moving all bzl into lib folder ([1707020](https://github.com/loopingz/rules_k8s_cd/commit/17070201435fe346423a419c69c1dd491b21249d))


### Bug Fixes

* move template argument to out for kustomize_gitops ([f78558d](https://github.com/loopingz/rules_k8s_cd/commit/f78558d40ddb3ef1e5de5e0080dba93ac50e5b96))

## [1.5.19](https://github.com/loopingz/rules_k8s_cd/compare/v1.5.18...v1.5.19) (2024-08-25)


### Bug Fixes

* add yq toolchain dep ([77385e4](https://github.com/loopingz/rules_k8s_cd/commit/77385e478c1d1c664b54bd572dc26cfdf54b434a))

## [1.5.18](https://github.com/loopingz/rules_k8s_cd/compare/v1.5.17...v1.5.18) (2024-08-21)


### Bug Fixes

* **deps:** update dependency bazel to v7.3.1 ([#187](https://github.com/loopingz/rules_k8s_cd/issues/187)) ([c02dd8c](https://github.com/loopingz/rules_k8s_cd/commit/c02dd8c505353a8acc5bcf54571ce8ace2ed5110))

## [1.5.17](https://github.com/loopingz/rules_k8s_cd/compare/v1.5.16...v1.5.17) (2024-08-11)


### Bug Fixes

* **deps:** update dependency grype to v0.79.5 ([#183](https://github.com/loopingz/rules_k8s_cd/issues/183)) ([9dea3fe](https://github.com/loopingz/rules_k8s_cd/commit/9dea3fe466f86097d274e5c6d0cf6c7666659e48))
* **deps:** update kubectl ([#179](https://github.com/loopingz/rules_k8s_cd/issues/179)) ([8be7841](https://github.com/loopingz/rules_k8s_cd/commit/8be78416c9d4cf1f80c95bf01138c5a3458dcb57))

## [1.5.16](https://github.com/loopingz/rules_k8s_cd/compare/v1.5.15...v1.5.16) (2024-07-08)


### Bug Fixes

* **deps:** update dependency aspect_bazel_lib to v2.7.8 ([#172](https://github.com/loopingz/rules_k8s_cd/issues/172)) ([23cda91](https://github.com/loopingz/rules_k8s_cd/commit/23cda912cd21f36cdf8f480d35170c48eb2f1ee9))
* **deps:** update dependency bazel to v7.2.1 ([#173](https://github.com/loopingz/rules_k8s_cd/issues/173)) ([bfddab1](https://github.com/loopingz/rules_k8s_cd/commit/bfddab1245854ba37f80ee33dcf7636d4d06cccc))
* **deps:** update dependency com_google_protobuf to v27.2 ([#174](https://github.com/loopingz/rules_k8s_cd/issues/174)) ([963e669](https://github.com/loopingz/rules_k8s_cd/commit/963e66965025a233c376aa6de9a886b4ce70f321))
* **deps:** update dependency grype to v0.79.2 ([#169](https://github.com/loopingz/rules_k8s_cd/issues/169)) ([dec5ff9](https://github.com/loopingz/rules_k8s_cd/commit/dec5ff9606c5c2e74f87519c0ca0163ffe39ade5))
* **deps:** update dependency io_bazel_rules_go to v0.48.1 ([#170](https://github.com/loopingz/rules_k8s_cd/issues/170)) ([738009a](https://github.com/loopingz/rules_k8s_cd/commit/738009a4fabf184920ebb6a40523405ab3d43b1c))

## [1.5.15](https://github.com/loopingz/rules_k8s_cd/compare/v1.5.14...v1.5.15) (2024-06-17)


### Bug Fixes

* **deps:** update deps ([176c970](https://github.com/loopingz/rules_k8s_cd/commit/176c9707bc6e75683398facfece8061f08e0fcd2))

## [1.5.14](https://github.com/loopingz/rules_k8s_cd/compare/v1.5.13...v1.5.14) (2024-06-08)


### Bug Fixes

* **deps:** update dependency bazel_skylib to v1.7.1 ([#161](https://github.com/loopingz/rules_k8s_cd/issues/161)) ([e39a4cb](https://github.com/loopingz/rules_k8s_cd/commit/e39a4cb5c495cdbcc5f19566ec6649a7f68be83b))

## [1.5.13](https://github.com/loopingz/rules_k8s_cd/compare/v1.5.12...v1.5.13) (2024-05-29)


### Bug Fixes

* **deps:** update dependency grype to v0.78.0 ([#156](https://github.com/loopingz/rules_k8s_cd/issues/156)) ([9ab82b6](https://github.com/loopingz/rules_k8s_cd/commit/9ab82b63236bc766b04fb9dd3b0da96971926714))

## [1.5.12](https://github.com/loopingz/rules_k8s_cd/compare/v1.5.11...v1.5.12) (2024-05-14)


### Bug Fixes

* **deps:** update dependency grype to v0.77.4 ([#145](https://github.com/loopingz/rules_k8s_cd/issues/145)) ([0d86f33](https://github.com/loopingz/rules_k8s_cd/commit/0d86f33451d7905f5c5cd734086183d099fcae6c))

## [1.5.11](https://github.com/loopingz/rules_k8s_cd/compare/v1.5.10...v1.5.11) (2024-05-09)


### Bug Fixes

* **deps:** update dependency aspect_bazel_lib to v2.7.3 ([#143](https://github.com/loopingz/rules_k8s_cd/issues/143)) ([cd51d1b](https://github.com/loopingz/rules_k8s_cd/commit/cd51d1b70ef53f97bb08255f2fb9f772257d1c0f))

## [1.5.10](https://github.com/loopingz/rules_k8s_cd/compare/v1.5.9...v1.5.10) (2024-04-29)


### Bug Fixes

* **deps:** update dependency grype to v0.77.1 ([#134](https://github.com/loopingz/rules_k8s_cd/issues/134)) ([913c1b5](https://github.com/loopingz/rules_k8s_cd/commit/913c1b566a06395a6cddbe872bcab18406c0b2e9))

## [1.5.9](https://github.com/loopingz/rules_k8s_cd/compare/v1.5.8...v1.5.9) (2024-04-26)


### Bug Fixes

* **deps:** update dependency aspect_rules_js to v1.41.2 ([#128](https://github.com/loopingz/rules_k8s_cd/issues/128)) ([08110ca](https://github.com/loopingz/rules_k8s_cd/commit/08110cab796840a4b9046144fcef84093a67ae25))

## [1.5.8](https://github.com/loopingz/rules_k8s_cd/compare/v1.5.7...v1.5.8) (2024-04-19)


### Bug Fixes

* **deps:** update nginx docker digest to b5873c5 ([#125](https://github.com/loopingz/rules_k8s_cd/issues/125)) ([229bac1](https://github.com/loopingz/rules_k8s_cd/commit/229bac1b141d6b97d3fc1354216dd3070532ceed))

## [1.5.7](https://github.com/loopingz/rules_k8s_cd/compare/v1.5.6...v1.5.7) (2024-04-11)


### Bug Fixes

* **deps:** update dependencies ([ae89e69](https://github.com/loopingz/rules_k8s_cd/commit/ae89e69f605db77eb5a6e7ea8ff76940fd5da14e))

## [1.5.6](https://github.com/loopingz/rules_k8s_cd/compare/v1.5.5...v1.5.6) (2024-03-04)


### Bug Fixes

* **deps:** update dependency rules_oci to v1.7.4 ([#106](https://github.com/loopingz/rules_k8s_cd/issues/106)) ([531990e](https://github.com/loopingz/rules_k8s_cd/commit/531990eae5ab9b018f4031b9fa81bb17230a643b))

## [1.5.5](https://github.com/loopingz/rules_k8s_cd/compare/v1.5.4...v1.5.5) (2024-02-15)


### Bug Fixes

* **deps:** update dependency grype to v0.74.5 ([#96](https://github.com/loopingz/rules_k8s_cd/issues/96)) ([c71ba84](https://github.com/loopingz/rules_k8s_cd/commit/c71ba8490fb9f0d67ca1cd908e287058a29bb68d))

## [1.5.4](https://github.com/loopingz/rules_k8s_cd/compare/v1.5.3...v1.5.4) (2024-02-04)


### Bug Fixes

* **deps:** update dependency grype to v0.74.4 ([#93](https://github.com/loopingz/rules_k8s_cd/issues/93)) ([e466e92](https://github.com/loopingz/rules_k8s_cd/commit/e466e92d1d9cd549972bfea8838300933af45f9d))

## [1.5.3](https://github.com/loopingz/rules_k8s_cd/compare/v1.5.2...v1.5.3) (2024-01-28)


### Bug Fixes

* **deps:** update dependency grype to v0.74.3 ([#90](https://github.com/loopingz/rules_k8s_cd/issues/90)) ([aee8024](https://github.com/loopingz/rules_k8s_cd/commit/aee8024f398c661bd9f76c53a131a74e9106ce8a))

## [1.5.2](https://github.com/loopingz/rules_k8s_cd/compare/v1.5.1...v1.5.2) (2024-01-22)


### Bug Fixes

* **deps:** update dependency bazel to v7.0.1 ([#84](https://github.com/loopingz/rules_k8s_cd/issues/84)) ([d724586](https://github.com/loopingz/rules_k8s_cd/commit/d72458692623b59cab3350544e7dcb0771cc2c8e))
* **deps:** update dependency io_bazel_rules_go to v0.45.1 ([#86](https://github.com/loopingz/rules_k8s_cd/issues/86)) ([d241127](https://github.com/loopingz/rules_k8s_cd/commit/d24112712fefca6cb77f81a8b98eeb922fd91117))

## [1.5.1](https://github.com/loopingz/rules_k8s_cd/compare/v1.5.0...v1.5.1) (2024-01-15)


### Bug Fixes

* **deps:** update nginx docker digest to 161ef4b ([#78](https://github.com/loopingz/rules_k8s_cd/issues/78)) ([87af021](https://github.com/loopingz/rules_k8s_cd/commit/87af021fc2126eca280f359fd25b8b0f264c04a2))

## [1.5.0](https://github.com/loopingz/rules_k8s_cd/compare/v1.4.3...v1.5.0) (2024-01-02)


### Features

* add secret/config generator ([f1a5078](https://github.com/loopingz/rules_k8s_cd/commit/f1a507890d048012807e97e88c165b848aa479a5))

## [1.4.3](https://github.com/loopingz/rules_k8s_cd/compare/v1.4.2...v1.4.3) (2023-12-23)


### Bug Fixes

* import from bazellib ([87877e7](https://github.com/loopingz/rules_k8s_cd/commit/87877e71892dc0fcc261300a06421fe9c9dd62b0))

## [1.4.2](https://github.com/loopingz/rules_k8s_cd/compare/v1.4.1...v1.4.2) (2023-12-23)


### Bug Fixes

* Update grype.bzl ([6fe3086](https://github.com/loopingz/rules_k8s_cd/commit/6fe3086dcb8c9418b9eddef243be3c6c69000b6a))

## [1.4.1](https://github.com/loopingz/rules_k8s_cd/compare/v1.4.0...v1.4.1) (2023-11-27)


### Bug Fixes

* **deps:** update dependencies ([378f825](https://github.com/loopingz/rules_k8s_cd/commit/378f82541ba42b07df457238b9f47b65cb5d91a1))

## [1.4.0](https://github.com/loopingz/rules_k8s_cd/compare/v1.3.0...v1.4.0) (2023-11-15)


### Features

* allow image direct references ([ade0eb0](https://github.com/loopingz/rules_k8s_cd/commit/ade0eb0ee4f08f98aa22829e4819a02e40f75c07))

## [1.3.0](https://github.com/loopingz/rules_k8s_cd/compare/v1.2.3...v1.3.0) (2023-11-12)


### Features

* allow to not provide a context ([dc18281](https://github.com/loopingz/rules_k8s_cd/commit/dc182812e1a21fad98735dceae44be59babddafd))


### Bug Fixes

* allow files for kubectl ([e882a4e](https://github.com/loopingz/rules_k8s_cd/commit/e882a4e03ec860899fce84ce0152d05925aede83))

## [1.2.3](https://github.com/loopingz/rules_k8s_cd/compare/v1.2.2...v1.2.3) (2023-10-13)


### Miscellaneous Chores

* **deps:** update actions/setup-node action to v3 ([#28](https://github.com/loopingz/rules_k8s_cd/issues/28)) ([96b708b](https://github.com/loopingz/rules_k8s_cd/commit/96b708b28854b741c39800ac460045529d465469))

## [1.2.2](https://github.com/loopingz/rules_k8s_cd/compare/v1.2.1...v1.2.2) (2023-10-12)


### Bug Fixes

* data files usage ([2a0c831](https://github.com/loopingz/rules_k8s_cd/commit/2a0c831960582cf0d4ffe5ec0fe3c9c198d9b535))

## [1.2.1](https://github.com/loopingz/rules_k8s_cd/compare/v1.2.0...v1.2.1) (2023-10-12)


### Bug Fixes

* kubectl data/context mismatch ([a12db26](https://github.com/loopingz/rules_k8s_cd/commit/a12db26a7e3fb11a2c93695edc0a63fe763b7ee9))

## [1.2.0](https://github.com/loopingz/rules_k8s_cd/compare/v1.1.0...v1.2.0) (2023-10-12)


### Features

* allow replacements in strategicMerge patch ([eaa070c](https://github.com/loopingz/rules_k8s_cd/commit/eaa070ccf3dcf109b6ab7a1b2aa6e578b933622d))


### Bug Fixes

* arm64 kubectl hash ([7f37d9c](https://github.com/loopingz/rules_k8s_cd/commit/7f37d9c15914b68c0e4a42cbd4adfe3bd7f93581))

## [1.1.0](https://github.com/loopingz/rules_k8s_cd/compare/v1.0.2...v1.1.0) (2023-10-03)


### Features

* add stamp replacement ([2487881](https://github.com/loopingz/rules_k8s_cd/commit/24878819e6b01601aaea3a28035c09d003901031))
* add substitution to kustomization_injector ([b6d3e33](https://github.com/loopingz/rules_k8s_cd/commit/b6d3e334fe10b205a2786eaf1b1be8cc0fcc22d2))
* add vars replacement in kustomization_injector ([1f202ff](https://github.com/loopingz/rules_k8s_cd/commit/1f202ff2ce75aa9465e784fd8d40b690aa1501ef))

## [1.0.2](https://github.com/loopingz/rules_k8s_cd/compare/v1.0.1...v1.0.2) (2023-09-30)


### Bug Fixes

* update grype to latest version ([4135209](https://github.com/loopingz/rules_k8s_cd/commit/4135209f203697c38d9186f9b40e6035fdb98f23))

## [1.0.1](https://github.com/loopingz/rules_k8s_cd/compare/v1.0.0...v1.0.1) (2023-06-26)


### Bug Fixes

* auto link context ([204a11d](https://github.com/loopingz/rules_k8s_cd/commit/204a11d89271bf3e53d915fe947f9b8bab4813d8))

## 1.0.0 (2023-06-24)


### Features

* add a kustomization_injector ([e94f98a](https://github.com/loopingz/rules_k8s_cd/commit/e94f98a110f1e7c71161cc8738b6913c2145a79a))
* add images injector and push for oci_image ([00bb41a](https://github.com/loopingz/rules_k8s_cd/commit/00bb41a9f61d21bd6832f76879401a98ad6d4476))
* add patches system ([eb47ff4](https://github.com/loopingz/rules_k8s_cd/commit/eb47ff440fa4f4f60befdf0e9b40785cc02a67d4))
* add show rule to help troubleshoot ([3464f0a](https://github.com/loopingz/rules_k8s_cd/commit/3464f0a1eae53e222e0c0a92e25d3e52a86a03f2))
* add write_source_files rule and kustomize macros ([4e0331a](https://github.com/loopingz/rules_k8s_cd/commit/4e0331a37d2ce8f6f887c39de57aae60d2317376))
* run_all rule and preparation for additional rules ([250bf45](https://github.com/loopingz/rules_k8s_cd/commit/250bf45fde359bf36b5469e7764303ae385c603a))


### Bug Fixes

* handle relative path and resource injection ([d5a7afa](https://github.com/loopingz/rules_k8s_cd/commit/d5a7afa33c650a46535ae9b5459c9afd6ed7360d))
* use Label to allow public rules ([125c7cf](https://github.com/loopingz/rules_k8s_cd/commit/125c7cf20d5d1827810bf1b0e2f6253ee8a0b221))
