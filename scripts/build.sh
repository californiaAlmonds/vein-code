#!/usr/bin/env bash
# Local build helper for Vein (Linux/macOS).
# Vein — the lightweight agentic IDE written in Blood (0.0.23, pre-alpha).
# 0.2.0-dev development prerelease; the binary is unsigned/unnotarized.
#
# Does: blood check -> blood test core/ (headless) -> build dist/vein.
#
# Blood discovery, in order:
#   1. $BLOOD_BIN (explicit path to the blood binary)
#   2. `blood` on PATH
#   3. Fallback: a bloodshot checkout's pinned toolchain,
#      $BLOODSHOT_DIR/.toolchain/blood-0.0.23-*/bin/blood
#      (BLOODSHOT_DIR defaults to ~/workspace/bloodshot). This is a
#      convenience for the maintainer's machine, not a requirement —
#      anyone else should install Blood 0.0.23 from
#      https://github.com/anomalyco/blood/releases/tag/v0.0.23
#      (see CONTRIBUTING.md) and put it on PATH or set BLOOD_BIN.
#
# Prerequisites:
#   Linux: Clang >= 19, wgpu-native v29, Wayland/XCB/xkbcommon/
#          FreeType/HarfBuzz/Fontconfig dev packages, Vulkan driver.
#          Set VEIN_CLANG to a wgpu-aware clang wrapper if wgpu lives
#          outside system paths (see CONTRIBUTING.md). This script sets
#          BLOOD_CC=scripts/blood-cc on Linux (strips Blood's bare `--`,
#          appends -fgnu-inline-asm; execs $VEIN_CLANG, default clang).
#   macOS: Apple Silicon, Xcode Command Line Tools >= 16.3.
# Headless core tests need none of the renderer pieces; building the
# app binary does. Without the renderer, ui.run returns 2 at runtime.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

# --- Locate blood -----------------------------------------------------
BLOOD=""
if [ -n "${BLOOD_BIN:-}" ]; then
  BLOOD="$BLOOD_BIN"
elif command -v blood >/dev/null 2>&1; then
  BLOOD="$(command -v blood)"
else
  BLOODSHOT_DIR="${BLOODSHOT_DIR:-$HOME/workspace/bloodshot}"
  for cand in "$BLOODSHOT_DIR"/.toolchain/blood-0.0.23-*/bin/blood; do
    if [ -x "$cand" ]; then BLOOD="$cand"; break; fi
  done
fi

if [ -z "$BLOOD" ] || [ ! -x "$BLOOD" ]; then
  echo "build.sh: Blood 0.0.23 not found." >&2
  echo "Install it from https://github.com/anomalyco/blood/releases/tag/v0.0.23" >&2
  echo "then put it on PATH or set BLOOD_BIN=/path/to/blood. See CONTRIBUTING.md." >&2
  exit 1
fi
echo "Using blood: $BLOOD"

# --- Platform compiler wrapper ---------------------------------------
case "$(uname -s)" in
  Linux)
    # Required on Linux: strict C23 otherwise breaks pkg/ui's
    # UI_LINUX_DEP_LIB (GNU inline asm). See scripts/blood-cc.
    export BLOOD_CC="$ROOT/scripts/blood-cc"
    chmod +x scripts/blood-cc
    echo "BLOOD_CC=$BLOOD_CC (VEIN_CLANG=${VEIN_CLANG:-clang})"
    ;;
  Darwin)
    # Apple clang from Xcode CLT >= 16.3; BLOOD_CC left as-is.
    ;;
  *)
    echo "build.sh: unsupported OS '$(uname -s)'. On Windows use scripts/build.ps1." >&2
    exit 1
    ;;
esac

# --- Check, test core (headless), build ------------------------------
echo "== blood check =="
"$BLOOD" check

echo "== blood test core/ (headless) =="
"$BLOOD" test core/

echo "== blood build vein.main =="
mkdir -p dist
"$BLOOD" build vein.main --release -o dist/vein

echo "Built dist/vein (unsigned/unnotarized 0.2.0-dev development build)."
