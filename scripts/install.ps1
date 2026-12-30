# Install Vein from a packaged archive (Windows, PowerShell 5.1 or 7).
# Mirror of scripts/install.sh. Installs to
# $env:LOCALAPPDATA\Programs\Vein\vein.exe (no admin needed).
# Vein builds are unsigned; SmartScreen may warn on first run - see
# docs\packaging.md. Windows ui is experimental upstream.
#
# Usage:
#   scripts\install.ps1 dist\vein-<version>-windows-x86_64.zip [-AddToPath]
#
# If a SHA256SUMS file sits next to the archive, the archive is
# verified against it first and installation refuses on mismatch.
# -AddToPath appends the install dir to the user PATH (opt-in;
# default only prints the instruction).
param(
    [Parameter(Mandatory = $true)][string]$Archive,
    [switch]$AddToPath
)
$ErrorActionPreference = 'Stop'

if (-not (Test-Path $Archive)) { throw "install.ps1: archive not found: $Archive" }
$Dir = Split-Path -Parent (Resolve-Path $Archive)
$Base = Split-Path -Leaf $Archive
$Sums = Join-Path $Dir "SHA256SUMS"

if (Test-Path $Sums) {
    $expected = $null
    foreach ($line in Get-Content $Sums) {
        if ($line -match '^([0-9a-fA-F]{64})\s+(.+)$' -and $Matches[2].Trim() -eq $Base) {
            $expected = $Matches[1].ToLowerInvariant()
        }
    }
    if (-not $expected) { throw "install.ps1: $Base not listed in SHA256SUMS - not installing." }
    $actual = (Get-FileHash $Archive -Algorithm SHA256).Hash.ToLowerInvariant()
    if ($actual -ne $expected) {
        throw "install.ps1: checksum verification FAILED for $Base - not installing."
    }
    Write-Host "Checksum verified for $Base"
} else {
    Write-Warning "No SHA256SUMS next to the archive; skipping verification."
}

$Tmp = Join-Path ([System.IO.Path]::GetTempPath()) ("vein-install-" + [guid]::NewGuid().ToString("N"))
New-Item -ItemType Directory -Force $Tmp | Out-Null
try {
    Expand-Archive -Path $Archive -DestinationPath $Tmp
    $Bin = Get-ChildItem $Tmp -Recurse -Filter vein.exe | Select-Object -First 1
    if (-not $Bin) { throw "install.ps1: no vein.exe inside $Base" }
    $Dest = Join-Path $env:LOCALAPPDATA "Programs\Vein"
    New-Item -ItemType Directory -Force $Dest | Out-Null
    Copy-Item $Bin.FullName (Join-Path $Dest "vein.exe") -Force
    Write-Host "Installed $Dest\vein.exe"
    if ($AddToPath) {
        $userPath = [Environment]::GetEnvironmentVariable("Path", "User")
        if ($userPath -notlike "*$Dest*") {
            [Environment]::SetEnvironmentVariable("Path", "$userPath;$Dest", "User")
            Write-Host "Added $Dest to your user PATH (new terminals will see it)."
        }
    } elseif ($env:Path -notlike "*$Dest*") {
        Write-Host "Note: $Dest is not on your PATH. Re-run with -AddToPath, or run $Dest\vein.exe directly."
    }
    & (Join-Path $Dest "vein.exe") --version
} finally {
    Remove-Item -Recurse -Force $Tmp -ErrorAction SilentlyContinue
}
