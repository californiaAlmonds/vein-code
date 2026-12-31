# Package a built Vein binary into a local archive (Windows; prep only,
# GitHub prerelease assets are individual executables, not archives,
# PowerShell 5.1 or 7). Mirror of scripts/package.sh.
# Vein - the lightweight agentic IDE written in Blood. Builds are
# UNSIGNED and Windows ui is experimental upstream; the version stays
# *-dev until a production release is cut. This script only packages; it
# does not build, sign, upload, or publish anything.
#
# Usage:
#   scripts\package.ps1 [-Binary dist\vein.exe] [-Version X] [-Arch x86_64]
#
# Output:
#   dist\vein-<version>-windows-<arch>.zip  (vein.exe, LICENSE,
#                                            README.md, STATUS.md,
#                                            PACKAGING.md)
#   dist\SHA256SUMS                         (regenerated for dist
#                                            archives)
param(
    [string]$Binary = "dist\vein.exe",
    [string]$Version = "",
    [string]$Arch = "x86_64"
)
$ErrorActionPreference = 'Stop'
$Root = Split-Path -Parent $PSScriptRoot
Set-Location $Root

if (-not $Version) {
    $line = Select-String -Path core\branding.blood -Pattern 'pub fn version\(\) -> str \{ "([^"]+)" \}' |
        Select-Object -First 1
    if ($line) { $Version = $line.Matches[0].Groups[1].Value }
}
if (-not $Version) { throw "package.ps1: could not read version from core\branding.blood" }
if ($Version -match '[^A-Za-z0-9._-]') { throw "package.ps1: version '$Version' contains unsafe characters" }
if ($Arch -notin @('x86_64','arm64')) { throw "package.ps1: -Arch must be x86_64 or arm64" }
if (-not (Test-Path $Binary)) {
    throw "package.ps1: binary not found at '$Binary'. Build first (scripts\build.ps1) or pass -Binary."
}

$Name = "vein-$Version-windows-$Arch"
$Stage = Join-Path "dist\pkg" $Name
if (Test-Path $Stage) { Remove-Item -Recurse -Force $Stage }
New-Item -ItemType Directory -Force $Stage | Out-Null
Copy-Item $Binary (Join-Path $Stage "vein.exe")
Copy-Item LICENSE, README.md, STATUS.md $Stage
Copy-Item docs\packaging.md (Join-Path $Stage "PACKAGING.md")

$Archive = "dist\$Name.zip"
if (Test-Path $Archive) { Remove-Item -Force $Archive }
Compress-Archive -Path $Stage -DestinationPath $Archive

# Regenerate SHA256SUMS for every archive in dist (basenames, the
# format sha256sum -c verifies on any platform).
$lines = Get-ChildItem dist -File |
    Where-Object { $_.Extension -in '.zip', '.gz' } |
    Sort-Object Name |
    ForEach-Object {
        $hash = (Get-FileHash $_.FullName -Algorithm SHA256).Hash.ToLowerInvariant()
        "$hash  $($_.Name)"
    }
$lines | Set-Content -Encoding ascii dist\SHA256SUMS

Write-Host "Packaged $Archive (unsigned, version $Version, Windows experimental)"
Write-Host "Checksums: dist\SHA256SUMS"
$lines | ForEach-Object { Write-Host $_ }
