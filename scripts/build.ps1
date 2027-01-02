# Local build helper for Vein (Windows, PowerShell 5.1 or 7).
# Vein - the lightweight agentic IDE written in Blood (0.0.23, pre-alpha).
# 0.3.0-dev development prerelease; the binary is unsigned.
#
# WARNING: Windows `ui` is EXPERIMENTAL upstream (Win32/D3D12/DirectWrite).
# This script mirrors scripts/build.sh (check -> core tests -> build),
# but a green run here is not a support promise.
#
# Does: blood check -> blood test core/ (headless) -> build dist\vein.exe.
#
# Blood discovery, in order:
#   1. $env:BLOOD_BIN (explicit path to blood.exe)
#   2. `blood` on PATH
#   3. Fallback: a bloodshot checkout's pinned toolchain,
#      $env:BLOODSHOT_DIR\.toolchain\blood-0.0.23-*\bin\blood.exe
#      (BLOODSHOT_DIR defaults to ~\workspace\bloodshot). Maintainer
#      convenience only - anyone else should install Blood 0.0.23 from
#      https://github.com/anomalyco/blood/releases/tag/v0.0.23
#      (Windows zip layout: bin\blood.exe + share\blood\std-store\;
#      keep them together) and put bin\ on PATH or set BLOOD_BIN.
#
# Prerequisites (upstream Windows ui): LLVM 19+ (lld-link, llvm-ar,
# llvm-dlltool, compiler-rt), Visual Studio C++ Build Tools (x64),
# Windows 10/11 SDK, wgpu-native v29 (MSVC x64). If LLVM lives outside
# C:\Program Files\LLVM, set $env:BLOOD_CC to the full clang.exe path.
# TODO-verify: how the ui host locates wgpu-native in a standalone
# build (WGPU_HOME is set below if .wgpu exists, but that contract is
# not yet proven outside bloodshot's windows-setup.ps1 staging).
# Headless core tests need none of the renderer pieces.

$ErrorActionPreference = 'Stop'
$Root = Split-Path -Parent $PSScriptRoot
Set-Location $Root

# --- Locate blood -----------------------------------------------------
$Blood = $null
if ($env:BLOOD_BIN) {
    $Blood = $env:BLOOD_BIN
} elseif (Get-Command blood.exe -ErrorAction SilentlyContinue) {
    $Blood = (Get-Command blood.exe).Source
} else {
    $BloodshotDir = if ($env:BLOODSHOT_DIR) { $env:BLOODSHOT_DIR } else { Join-Path $HOME 'workspace\bloodshot' }
    $cand = Get-ChildItem -Path (Join-Path $BloodshotDir '.toolchain') -Directory -Filter 'blood-0.0.23-*' -ErrorAction SilentlyContinue |
        ForEach-Object { Join-Path $_.FullName 'bin\blood.exe' } |
        Where-Object { Test-Path $_ } |
        Select-Object -First 1
    if ($cand) { $Blood = $cand }
}

if (-not $Blood -or -not (Test-Path $Blood)) {
    Write-Error "Blood 0.0.23 not found. Install from https://github.com/anomalyco/blood/releases/tag/v0.0.23, put bin\ on PATH or set BLOOD_BIN. See CONTRIBUTING.md."
    exit 1
}
Write-Host "Using blood: $Blood"
Write-Host "Note: Windows ui is experimental upstream; binary will be unsigned."

# --- Compiler / wgpu hints -------------------------------------------
if (-not $env:BLOOD_CC) {
    $clang = Get-Command clang.exe -ErrorAction SilentlyContinue
    if ($clang) {
        $env:BLOOD_CC = $clang.Source
        Write-Host "BLOOD_CC=$env:BLOOD_CC"
    } elseif (Test-Path 'C:\Program Files\LLVM\bin\clang.exe') {
        $env:BLOOD_CC = 'C:\Program Files\LLVM\bin\clang.exe'
        Write-Host "BLOOD_CC=$env:BLOOD_CC"
    } else {
        Write-Warning "clang.exe not found. Install LLVM 19+ or set BLOOD_CC. Build will likely fail."
    }
}
if (-not $env:WGPU_HOME -and (Test-Path (Join-Path $Root '.wgpu'))) {
    $env:WGPU_HOME = Join-Path $Root '.wgpu'
    Write-Host "WGPU_HOME=$env:WGPU_HOME (TODO-verify contract, see header)"
}

# --- Check, test core (headless), build ------------------------------
Write-Host "== blood check =="
& $Blood check
if ($LASTEXITCODE -ne 0) { throw "blood check failed ($LASTEXITCODE)" }

Write-Host "== blood test core/ (headless) =="
& $Blood test core/
if ($LASTEXITCODE -ne 0) { throw "blood test core/ failed ($LASTEXITCODE)" }

Write-Host "== blood build vein.main =="
New-Item -ItemType Directory -Force dist | Out-Null
& $Blood build vein.main --release -o dist\vein.exe
if ($LASTEXITCODE -ne 0) { throw "blood build failed ($LASTEXITCODE)" }

Write-Host "Built dist\vein.exe (unsigned 0.3.0-dev development build, Windows experimental)."
