#!/data/data/com.termux/files/usr/bin/bash
# Install OpenCode's ARM64/Bionic release into Termux.
set -Eeuo pipefail

REPO="Arifzyn19/opencode-termux-build"
API="https://api.github.com/repos/${REPO}"
BASE="https://github.com/${REPO}/releases/download"
BIN_NAME="opencode"

say() { printf '==> %s\n' "$*"; }
die() { printf 'Error: %s\n' "$*" >&2; exit 1; }

[ -n "${PREFIX:-}" ] || die "This installer must run inside Termux."
[ "$(uname -s)" = "Linux" ] || die "Unsupported operating system."
ARCH="$(uname -m)"
case "$ARCH" in
  aarch64|arm64) ;;
  *) die "Unsupported architecture: $ARCH (this build is ARM64 only)." ;;
esac

command -v curl >/dev/null 2>&1 || die "curl is required. Run: pkg install curl"
command -v sha256sum >/dev/null 2>&1 || die "sha256sum is required. Run: pkg install coreutils"
if ! command -v jq >/dev/null 2>&1; then
  say "Installing jq..."
  pkg install -y jq
fi

VERSION="${OPENCODE_VERSION:-}"
if [ -n "$VERSION" ]; then
  TAG="$VERSION"
  case "$TAG" in v*) ;; *) TAG="v$TAG" ;; esac
  RELEASE_JSON="$(curl -fsSL -H 'Accept: application/vnd.github+json' "$API/releases/tags/$TAG")" \
    || die "Release $TAG not found or not publicly published."
else
  RELEASE_JSON="$(curl -fsSL -H 'Accept: application/vnd.github+json' "$API/releases/latest")" \
    || die "No published stable release found. Draft releases cannot be installed."
  TAG="$(printf '%s' "$RELEASE_JSON" | jq -r '.tag_name // empty')"
fi

[ -n "$TAG" ] || die "Could not determine release tag."
ASSET_URL="$(printf '%s' "$RELEASE_JSON" | jq -r --arg n "$BIN_NAME" '.assets[]? | select(.name == $n) | .browser_download_url' | head -n 1)"
SUMS_URL="$(printf '%s' "$RELEASE_JSON" | jq -r '.assets[]? | select(.name == "SHA256SUMS") | .browser_download_url' | head -n 1)"
[ -n "$ASSET_URL" ] || die "Release $TAG does not contain the '$BIN_NAME' binary."

TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
say "Downloading OpenCode $TAG for Termux ARM64..."
curl -fL --retry 3 "$ASSET_URL" -o "$TMP/$BIN_NAME"

if [ -n "$SUMS_URL" ]; then
  curl -fL --retry 3 "$SUMS_URL" -o "$TMP/SHA256SUMS"
  EXPECTED="$(awk '$2 == "opencode" {print $1}' "$TMP/SHA256SUMS")"
  [ -n "$EXPECTED" ] || die "SHA256SUMS does not contain an opencode entry."
  printf '%s  %s\n' "$EXPECTED" "$TMP/$BIN_NAME" | sha256sum -c - >/dev/null \
    || die "Binary checksum verification failed."
  say "SHA-256 verified."
else
  say "Warning: this release has no SHA256SUMS asset; skipping checksum verification."
fi

chmod 755 "$TMP/$BIN_NAME"
mkdir -p "$PREFIX/bin"
install -m 755 "$TMP/$BIN_NAME" "$PREFIX/bin/opencode"
say "Installed to $PREFIX/bin/opencode"
"$PREFIX/bin/opencode" --version || die "Binary installed, but its version smoke test failed."
say "Done. Run: opencode"
