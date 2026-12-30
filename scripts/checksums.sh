#!/usr/bin/env bash
# Print SHA-256 checksums for the given files, one per line as
# "<hash>  <basename>" — the format `sha256sum -c` / `shasum -a 256 -c`
# verify, and what scripts/package.sh writes to dist/SHA256SUMS.
# Basenames only, so the file verifies from inside dist/.
# Missing files are skipped with a warning (package.sh passes globs
# that may not match); exit is non-zero only if nothing was hashed.
set -uo pipefail

if command -v sha256sum >/dev/null 2>&1; then
  SHA=(sha256sum)
elif command -v shasum >/dev/null 2>&1; then
  SHA=(shasum -a 256)
else
  echo "checksums.sh: neither sha256sum nor shasum found" >&2
  exit 1
fi

hashed=0
for f in "$@"; do
  if [ ! -f "$f" ]; then
    echo "checksums.sh: skipping missing '$f'" >&2
    continue
  fi
  if ! hash="$("${SHA[@]}" "$f" | awk '{print $1}')" || [ -z "$hash" ]; then
    echo "checksums.sh: failed to hash '$f'" >&2
    exit 1
  fi
  printf '%s  %s\n' "$hash" "$(basename "$f")"
  hashed=$((hashed + 1))
done

[ "$hashed" -gt 0 ]
