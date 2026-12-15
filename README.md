# OpenCode for Termux

Native Android/Termux build of [OpenCode](https://github.com/anomalyco/opencode) for **ARM64 / Android Bionic**.

This repository maintains a downstream build kit: pinned build inputs, a small patch series, and GitHub Actions automation. It does not claim that upstream OpenCode officially supports Android.

## Status

- Target: Android 10+ / aarch64 (ARM64), running directly in Termux.
- Runtime: patched Bun for Android Bionic.
- TUI: Android/Bionic-compatible OpenTUI packages.
- Outputs: standalone `opencode` binary, Termux `.deb`, SHA-256 checksums.
- Releases are published only after the build and packaging jobs complete.

## Build inputs

<!-- versions:table -->
| Component | Version |
|---|---|
| OpenCode upstream | `2.5.1` |
| OpenTUI / AndroidTUI | `0.9.12` |
| Bun Termux | `1.4.5-patched` |
| Bun PTY | `0.4.11` |
<!-- /versions:table -->

The exact pins are maintained in [versions.json](./versions.json). They are based on the currently verified Termux/Bionic build ecosystem; update them only together with a successful patch-apply and device smoke test.

## Build

Open **Actions → opencode → Run workflow**. For the first build, select:

- `channel`: `stable`
- `version`: `2.5.1` (the current upstream stable pin)
- `dry_run`: `false`
- `draft`: `true` (recommended for the first validation)

The first run should be pinned to the stable version above. The workflow uses an ARM64 GitHub-hosted runner and creates a draft release for review. The initial kit tracks the stable channel only; do not select `auto` until channel branches and the upstream watcher have been configured. Do not promote a release until the artifact is installed and tested on a real Termux device.

## Install (after a verified release)

Once a release is published, the recommended installer downloads the ARM64 binary, verifies its SHA-256 checksum, and installs it into Termux:

```sh
curl -fsSL https://raw.githubusercontent.com/Arifzyn19/opencode-termux-build/main/install.sh | bash
```

To install a specific published version:

```sh
curl -fsSL https://raw.githubusercontent.com/Arifzyn19/opencode-termux-build/main/install.sh | OPENCODE_VERSION=2.5.1 bash
```

Alternatively, download the `.deb` asset and install it with:

```sh
pkg install ./opencode_<version>_aarch64.deb
opencode --version
```

## Architecture

1. Fetch a pinned upstream OpenCode tag or commit.
2. Rewrite package references to the AndroidTUI/Bionic-compatible packages.
3. Apply the maintained Termux patch series; fail closed if a patch no longer applies.
4. Build the self-contained executable with the patched Bun runtime in the Termux build environment.
5. Package the executable and generate checksums.
6. Publish a GitHub Release only after CI succeeds.

See [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) and [docs/BUILDING.md](docs/BUILDING.md).

## Upstream and third-party acknowledgements

This repository's initial build kit and Android/Bionic patch set are adapted from
[bd-loser/opencode-bionic](https://github.com/bd-loser/opencode-bionic). The relevant scripts and patches retain their upstream origin and are included here to make this downstream build independently maintainable. Related dependencies:

- [anomalyco/opencode](https://github.com/anomalyco/opencode)
- [bd-loser/bun-termux](https://github.com/bd-loser/bun-termux)
- [bd-loser/opentui](https://github.com/bd-loser/opentui)

Please review the upstream projects' licenses and notices when redistributing binaries or source changes. This repository is not affiliated with or endorsed by the OpenCode maintainers.

## License

The OpenCode upstream project is MIT-licensed. The downstream build scripts and patches imported from opencode-bionic remain subject to their original license and attribution. See [NOTICE.md](NOTICE.md).
