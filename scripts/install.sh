#!/usr/bin/env bash
# Install Vein from a packaged archive (Linux/macOS). No sudo by
# default: installs to ${PREFIX:-$HOME/.local}/bin/vein.
# Vein builds are unsigned/unnotarized; on macOS Gatekeeper may
# quarantine a downloaded archive — see docs/packaging.md.
#
# Usage:
#   scripts/install.sh dist/vein-<version>-<os>-<arch>.tar.gz
#
# If a SHA256SUMS file sits next to the archive, the archive is
# verified against it first and installation refuses on mismatch.
# A SHA256SUMS that exists but is not a regular file (directory,
# FIFO, dangling symlink, ...) also refuses — verification is
# never silently skipped because of its type.
set -euo pipefail

ARCHIVE="${1:-}"
if [ -z "$ARCHIVE" ] || [ ! -f "$ARCHIVE" ]; then
  echo "usage: scripts/install.sh <vein-<version>-<os>-<arch>.tar.gz>" >&2
  exit 2
fi

DIR="$(cd "$(dirname "$ARCHIVE")" && pwd)"
BASE="$(basename "$ARCHIVE")"

# A SHA256SUMS that exists (or is a symlink, incl. dangling) but
# is not a regular file — directory, FIFO, device, socket — must
# refuse, never silently skip verification: a FIFO named
# SHA256SUMS would otherwise fall through to the no-checksum path.
if [ -e "$DIR/SHA256SUMS" ] || [ -L "$DIR/SHA256SUMS" ]; then
  if [ ! -f "$DIR/SHA256SUMS" ]; then
    echo "install.sh: $DIR/SHA256SUMS exists but is not a regular file — not installing." >&2
    exit 1
  fi
fi

if [ -f "$DIR/SHA256SUMS" ]; then
  echo "Verifying $BASE against $DIR/SHA256SUMS"
  if command -v sha256sum >/dev/null 2>&1; then SHA=(sha256sum); else SHA=(shasum -a 256); fi
  # Verify only this archive's line, by exact field comparison
  # (mirror of install.ps1): a substring match would let a line for
  # "$BASE.bak" vouch for an unverified "$BASE". SHA256SUMS lines
  # are "<sha256>  <basename>" (or "<sha256> *<basename>").
  EXPECTED=""
  while IFS= read -r line || [ -n "$line" ]; do
    hash="${line%%[[:space:]]*}"
    rest="${line#"$hash"}"
    rest="${rest#"${rest%%[![:space:]]*}"}"
    rest="${rest#\*}"
    rest="${rest%$'\r'}"
    if [ "$rest" = "$BASE" ]; then
      EXPECTED="$(printf '%s' "$hash" | tr 'A-F' 'a-f')"
    fi
  done < "$DIR/SHA256SUMS"
  if [ -z "$EXPECTED" ]; then
    echo "install.sh: $BASE not listed in SHA256SUMS — not installing." >&2
    exit 1
  fi
  ACTUAL="$("${SHA[@]}" "$ARCHIVE" | awk '{print $1}')"
  if [ "$ACTUAL" != "$EXPECTED" ]; then
    echo "install.sh: checksum verification FAILED for $BASE — not installing." >&2
    exit 1
  fi
  echo "Checksum verified for $BASE"
else
  echo "install.sh: no SHA256SUMS next to the archive; skipping verification." >&2
fi

# Refuse archives with absolute/traversal entries or links: a
# checksum beside an untrusted archive proves nothing about intent.
if tar -tzf "$ARCHIVE" | grep -Eq '(^/|(^|/)\.\.(/|$))'; then
  echo "install.sh: archive contains unsafe paths — not installing." >&2; exit 1
fi
if tar -tvzf "$ARCHIVE" | grep -Eq '^[lh]'; then
  echo "install.sh: archive contains links — not installing." >&2; exit 1
fi

TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
tar -xzf "$ARCHIVE" -C "$TMP"
BIN="$(find "$TMP" -maxdepth 2 -type f -name vein | head -n 1)"
if [ -z "$BIN" ]; then
  echo "install.sh: no 'vein' binary inside $BASE" >&2
  exit 1
fi

PREFIX="${PREFIX:-$HOME/.local}"
mkdir -p "$PREFIX/bin"
install -m 0755 "$BIN" "$PREFIX/bin/vein"
echo "Installed $PREFIX/bin/vein"
case ":$PATH:" in
  *":$PREFIX/bin:"*) ;;
  *) echo "Note: $PREFIX/bin is not on your PATH. Add it, or run $PREFIX/bin/vein directly." ;;
esac
"$PREFIX/bin/vein" --version || true
