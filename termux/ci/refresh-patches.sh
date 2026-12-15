#!/usr/bin/env bash
set -euo pipefail
TARGET="${1:?usage: refresh-patches.sh <target_dir>}"
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
VERSION="$(bun "$ROOT/termux/ci/versions.ts" print | awk -F= '$1=="OPENCODE_VERSION"{print $2}')"
TAG="v${VERSION#v}"
git -C "$TARGET" rev-parse --verify "$TAG" >/dev/null
BASE="$(git -C "$TARGET" rev-parse "$TAG")"
HEAD="$(git -C "$TARGET" rev-parse HEAD)"
[ "$BASE" != "$HEAD" ] || { echo 'No downstream commits to export' >&2; exit 1; }
mkdir -p "$ROOT/termux/patches"; rm -f "$ROOT"/termux/patches/*.patch
git -C "$TARGET" format-patch --no-numbered --zero-commit --no-signature -o "$ROOT/termux/patches" "$BASE..HEAD"
