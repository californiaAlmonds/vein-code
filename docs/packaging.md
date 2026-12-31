# Vein packaging

Vein (brand **vein.code**) is a lightweight agentic IDE written in
Blood. This document is the packaging contract: artifact naming,
checksums, and per-OS install. A **v0.2.0-dev development
prerelease exists** (https://github.com/californiaAlmonds/vein-code/releases/tag/v0.2.0-dev)
with unsigned Linux/macOS/Windows executables attached individually (no zip archives); builds report
`0.2.0-dev`, and every artifact is **unsigned** (and on macOS
**unnotarized**). The scripts here sign, upload, and publish
nothing; cutting any release is a separate, explicit maintainer
action.

## Release assets (GitHub prerelease)

Release builds are attached to the GitHub prerelease as individual
executables, not archives:

```
vein-linux-x86_64          Linux x86_64
vein-macos-arm64           macOS Apple Silicon
vein-windows-x86_64.exe    Windows x86_64 (experimental upstream ui)
```

Linux/macOS: `chmod +x <file>` then run it. The Linux executable needs
system libraries (Wayland/XCB, xkbcommon, HarfBuzz, Fontconfig,
FreeType) and a Vulkan driver; wgpu is statically linked. macOS:
unsigned/unnotarized, so Gatekeeper may quarantine it — after trusting
the source, `xattr -dr com.apple.quarantine vein-macos-arm64`. Windows:
unsigned, so SmartScreen may warn ("More info" then "Run anyway").
`--version` reports `0.2.0-dev`. GitHub's auto-generated source-code
archives on the release page are not release builds.

## Local archive packaging (prep only, not the release format)

```
vein-<version>-<os>-<arch>.tar.gz    Linux, macOS
vein-<version>-windows-<arch>.zip    Windows (experimental upstream ui)
SHA256SUMS                           one line per archive, basenames
```

- `<version>` is `vein.core.version()` in `core/branding.blood`, the
  single source of truth. It stays `0.2.0-dev` until a production
  release is actually cut; a `-dev` artifact is a development
  build (the v0.2.0-dev prerelease included), not a production
  release, however it is packaged.
- `<os>` is `linux`, `macos`, or `windows`; `<arch>` is `x86_64` or
  `arm64` (macOS builds are Apple Silicon arm64).
- Archive contents: the binary (`vein` / `vein.exe`), `LICENSE`,
  `README.md`, `STATUS.md`, and this file as `PACKAGING.md`, under a
  single `vein-<version>-<os>-<arch>/` directory.

## Building and packaging

```sh
scripts/build.sh        # check + core tests + dist/vein   (Linux/macOS)
scripts/package.sh      # dist/vein-<version>-<os>-<arch>.tar.gz + dist/SHA256SUMS
```

```powershell
scripts\build.ps1       # check + core tests + dist\vein.exe (Windows)
scripts\package.ps1     # dist\vein-<version>-windows-<arch>.zip + dist\SHA256SUMS
```

`package.sh` / `package.ps1` accept `--binary` / `-Binary`,
`--version` / `-Version`, and arch overrides for CI matrices that
build on one host for another target. They never build, sign, or
upload. `scripts/checksums.sh <files...>` prints the `SHA256SUMS`
format (`<sha256>  <basename>`) for any file set.

## Verifying a local archive (prep only)

Release executables are not archives and ship without `SHA256SUMS`;
this section applies only to locally packaged archives.

From the directory holding the archive and `SHA256SUMS`:

```sh
sha256sum -c SHA256SUMS        # Linux
shasum -a 256 -c SHA256SUMS    # macOS
```

```powershell
(Get-FileHash .\vein-<version>-windows-x86_64.zip -Algorithm SHA256).Hash
# compare against the matching line in SHA256SUMS
```

A checksum proves the file matches what the packager hashed; it
does not prove who packaged it. Until signed releases exist, only
trust files from the project's own release page, and check the
hash there rather than a hash shipped beside an untrusted copy.

## Installing from a local archive (prep only)

Linux / macOS (installs to `~/.local/bin/vein`, no sudo; verifies
the checksum first when `SHA256SUMS` is beside the archive):

```sh
scripts/install.sh vein-<version>-<os>-<arch>.tar.gz
PREFIX=/usr/local scripts/install.sh vein-<version>-<os>-<arch>.tar.gz  # may need sudo
```

macOS note: the binary is unnotarized. A downloaded archive may be
quarantined by Gatekeeper; after verifying the checksum, clear it
explicitly if you trust the source:
`xattr -dr com.apple.quarantine ~/.local/bin/vein`.

Windows (installs to `%LOCALAPPDATA%\Programs\Vein\vein.exe`, no
admin; verifies the checksum first when `SHA256SUMS` is beside the
archive):

```powershell
scripts\install.ps1 .\vein-<version>-windows-x86_64.zip
scripts\install.ps1 .\vein-<version>-windows-x86_64.zip -AddToPath
```

Windows note: the binary is unsigned, so SmartScreen may warn on
first run ("More info" → "Run anyway" after verifying the
checksum). Windows `ui` is experimental upstream in Blood 0.0.23;
Windows builds are best-effort, not a parity promise.

Runtime prerequisites are the platform libraries in
[architecture.md](architecture.md) / the CI workflow (Linux:
Vulkan driver, Wayland/XCB/xkbcommon, FreeType/HarfBuzz/Fontconfig;
macOS: Apple Silicon). The agent needs your own OpenAI-compatible
endpoint and key (BYOK) — see the README; no key is bundled.

## What still blocks a 1.0 release

Packaging prep and a dev prerelease are not a production
release. Still open, roughly in order:
signed/notarized builds (macOS notarization, Windows signing),
closing or explicitly re-scoping the security residuals in
[STATUS.md](../STATUS.md), async agent/run execution and editor
clipboard (both wait on upstream Blood `ui` surface), and a version
bump in `core/branding.blood` as the deliberate release act.
