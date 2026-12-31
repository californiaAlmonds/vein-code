#!/usr/bin/env bash
# Package a built Vein binary into a local archive (Linux/macOS; prep only,
# GitHub prerelease assets are individual executables, not archives).
# Vein — the lightweight agentic IDE written in Blood. Builds are
# UNSIGNED and (macOS) UNNOTARIZED until signing exists; the version
# stays *-dev until a production release is cut. This script only packages;
# it does not build, sign, upload, or publish anything.
#
# Usage:
#   scripts/package.sh [--binary PATH] [--version X] [--os OS] [--arch ARCH]
#
# Defaults: --binary dist/vein, --version from core/branding.blood
# (single source of truth), --os/--arch from uname, normalized to
# linux|macos and x86_64|arm64.
#
# Output:
#   dist/vein-<version>-<os>-<arch>.tar.gz   (vein, LICENSE, README.md,
#                                             STATUS.md, docs/packaging.md)
#   dist/SHA256SUMS                          (regenerated for dist/*.tar.gz
#                                             and dist/*.zip if present)
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

BINARY="dist/vein"
VERSION=""
OS=""
ARCH=""
while [ $# -gt 0 ]; do
  case "$1" in
    --binary) BINARY="$2"; shift 2 ;;
    --version) VERSION="$2"; shift 2 ;;
    --os) OS="$2"; shift 2 ;;
    --arch) ARCH="$2"; shift 2 ;;
    *) echo "package.sh: unknown argument '$1'" >&2; exit 2 ;;
  esac
done

if [ -z "$VERSION" ]; then
  VERSION="$(sed -n 's/.*pub fn version() -> str { "\([^"]*\)" }.*/\1/p' core/branding.blood)"
fi
if [ -z "$VERSION" ]; then
  echo "package.sh: could not read version from core/branding.blood" >&2
  exit 1
fi
case "$VERSION" in
  *[!A-Za-z0-9._-]*)
    echo "package.sh: version '$VERSION' contains unsafe characters" >&2
    exit 1 ;;
esac

if [ -z "$OS" ]; then
  case "$(uname -s)" in
    Linux) OS="linux" ;;
    Darwin) OS="macos" ;;
    *) echo "package.sh: unsupported OS '$(uname -s)'. On Windows use scripts/package.ps1." >&2; exit 1 ;;
  esac
fi
if [ -z "$ARCH" ]; then
  case "$(uname -m)" in
    x86_64|amd64) ARCH="x86_64" ;;
    arm64|aarch64) ARCH="arm64" ;;
    *) echo "package.sh: unsupported arch '$(uname -m)' (pass --arch to override)" >&2; exit 1 ;;
  esac
fi

case "$OS" in linux|macos) ;; *) echo "package.sh: --os must be linux or macos" >&2; exit 2 ;; esac
case "$ARCH" in x86_64|arm64) ;; *) echo "package.sh: --arch must be x86_64 or arm64" >&2; exit 2 ;; esac

if [ ! -f "$BINARY" ]; then
  echo "package.sh: binary not found at '$BINARY'. Build first (scripts/build.sh) or pass --binary." >&2
  exit 1
fi

NAME="vein-${VERSION}-${OS}-${ARCH}"
STAGE="dist/pkg/${NAME}"
rm -rf "$STAGE"
mkdir -p "$STAGE"
cp "$BINARY" "$STAGE/vein"
chmod +x "$STAGE/vein"
cp LICENSE README.md STATUS.md "$STAGE/"
cp docs/packaging.md "$STAGE/PACKAGING.md"

mkdir -p dist
ARCHIVE="dist/${NAME}.tar.gz"
rm -f "$ARCHIVE"
# Deterministic where GNU tar is available; bsdtar (macOS) gets a
# plain archive. Either way the checksum below is the integrity pin.
if tar --version 2>/dev/null | grep -q "GNU tar"; then
  tar --sort=name --owner=0 --group=0 --numeric-owner \
      --mtime='UTC 2026-01-01' -czf "$ARCHIVE" -C dist/pkg "$NAME"
else
  tar -czf "$ARCHIVE" -C dist/pkg "$NAME"
fi

# Regenerate checksums for every archive in dist/ so SHA256SUMS
# always describes the whole set, never just the newest file.
# shellcheck disable=SC2086
scripts/checksums.sh dist/*.tar.gz dist/*.zip > dist/SHA256SUMS 2>/dev/null || \
  scripts/checksums.sh "$ARCHIVE" > dist/SHA256SUMS

echo "Packaged $ARCHIVE (unsigned/unnotarized, version $VERSION)"
echo "Checksums: dist/SHA256SUMS"
cat dist/SHA256SUMS
