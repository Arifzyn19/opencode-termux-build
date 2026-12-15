# Architecture

This is a downstream Android/Bionic build kit, not a fork of the full OpenCode source tree.

```
versions.json                 pinned upstream/runtime/TUI versions
termux/patches/               minimal downstream patch series
termux/ci/                    fetch, prepare, build and package scripts
.github/workflows/opencode.yml  ARM64 build and release automation
```

## Why a native build is needed

The normal Linux OpenCode package targets glibc, while Android uses Bionic. OpenCode's TUI also depends on native terminal libraries. The build therefore needs:

- a Bun runtime patched for Termux/Bionic;
- Android ARM64-compatible OpenTUI native packages;
- a small downstream patch set to adapt OpenCode's dependency and runtime assumptions.

## Build pipeline

1. Resolve upstream stable release or an explicitly selected ref.
2. Prepare a clean upstream source tree.
3. Apply pinned AndroidTUI package substitutions and the patch series.
4. Build on an ARM64 runner using the Termux-compatible build container.
5. Inspect and package the output as a standalone binary and Termux package.
6. Attach SHA-256 checksums to a GitHub Release.

Patch failures must stop the build. Do not bypass a failed patch with fuzzy application or silently drop a patch.

## Provenance

The initial pipeline scripts and patch set were adapted from [bd-loser/opencode-bionic](https://github.com/bd-loser/opencode-bionic). Keep the upstream attribution and license notices when modifying or redistributing these files.
