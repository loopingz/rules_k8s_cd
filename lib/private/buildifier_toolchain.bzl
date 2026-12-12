load("//lib/private:toolchain_factory.bzl", "create_toolchain")

_binaries = {
    "darwin_amd64": ("https://github.com/bazelbuild/buildtools/releases/download/v10.3.0/buildifier-darwin-amd64", "3a1d2225c7f7c98a0056b854b6bb7dd284d26dc100f49ccdbbc3a68365fcf38c"),
    "darwin_arm64": ("https://github.com/bazelbuild/buildtools/releases/download/v10.3.0/buildifier-darwin-arm64", "acd6c073fe7fba522e01493d624bef9ce10fb9792fc49edf8447a8e17983b2ac"),
    "linux_amd64": ("https://github.com/bazelbuild/buildtools/releases/download/v10.3.0/buildifier-linux-amd64", "5593d3228f4b1d81a43d6f9672dccd9c09bb760352e5c990250475f03f541e0a"),
    "linux_arm64": ("https://github.com/bazelbuild/buildtools/releases/download/v10.3.0/buildifier-linux-arm64", "fd1aac1714bd0beb9a905b780151e305ec550f0acf2e039677015f06703dea25"),
}

DEFAULT_BUILDIFIER_REPOSITORY = "buildifier"

BUILDIFIER_PLATFORMS = {
    "darwin_amd64": struct(
        release_platform = "macos-amd64",
        compatible_with = [
            "@platforms//os:macos",
            "@platforms//cpu:x86_64",
        ],
    ),
    "darwin_arm64": struct(
        release_platform = "macos-arm64",
        compatible_with = [
            "@platforms//os:macos",
            "@platforms//cpu:aarch64",
        ],
    ),
    "linux_amd64": struct(
        release_platform = "linux-amd64",
        compatible_with = [
            "@platforms//os:linux",
            "@platforms//cpu:x86_64",
        ],
    ),
    "linux_arm64": struct(
        release_platform = "linux-arm64",
        compatible_with = [
            "@platforms//os:linux",
            "@platforms//cpu:aarch64",
        ],
    ),
}

_toolchain = create_toolchain(
    name = "buildifier",
    binaries = _binaries,
    platforms = BUILDIFIER_PLATFORMS,
)

BuildifierInfo = _toolchain.info_provider
buildifier_toolchain = _toolchain.toolchain_rule
buildifier_toolchains_repo = _toolchain.toolchains_repo
buildifier_platform_repo = _toolchain.platform_repo
buildifier_host_alias_repo = _toolchain.host_alias_repo
