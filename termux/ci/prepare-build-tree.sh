#!/usr/bin/env bash
set -euo pipefail
TARGET="${1:?usage: prepare-build-tree.sh <target_dir> [version]}"
VERSION="${2:-}"
CI_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(cd "$CI_DIR/../.." && pwd)"
bash "$CI_DIR/fetch-upstream.sh" "$TARGET" "$VERSION"
bun "$CI_DIR/versions.ts" apply --target "$TARGET"
git -C "$TARGET" add -A
git -C "$TARGET" -c user.name='Termux build' -c user.email='build@localhost' commit -m 'Termux config delta' >/dev/null
bash "$CI_DIR/apply-patches.sh" "$TARGET"
echo "Build tree ready: $TARGET"
