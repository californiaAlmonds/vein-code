# Vein packaging

Vein (brand **vein.code**) is a lightweight agentic IDE written in
Blood. This document is the packaging contract: artifact naming,
checksums, and per-OS install. A **v0.1.0-dev development
prerelease exists** (https://github.com/californiaAlmonds/vein-code/releases/tag/v0.1.0-dev)
with unsigned Linux/macOS/Windows zips attached; builds report
`0.1.0-dev`, and every artifact is **unsigned** (and on macOS
**unnotarized**). The scripts here sign, upload, and publish
nothing; cutting any release is a separate, explicit maintainer
action.

## Artifact naming

```
vein-<version>-<os>-<arch>.tar.gz    Linux, macOS
vein-<version>-windows-<arch>.zip    Windows (experimental upstream ui)
SHA256SUMS                           one line per archive, basenames
```

- `<version>` is `vein.core.version()` in `core/branding.blood`, the
  single source of truth. It stays `0.1.0-dev` until a production
  release is actually cut; a `-dev` artifact is a development
  build (the v0.1.0-dev prerelease included), not a production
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

## Verifying a download

From the directory holding the archive and `SHA256SUMS`:

```sh
sha256sum -c SHA256SUMS        # Linux
shasum -a 256 -c SHA256SUMS    # macOS
```

```powershell
(Get-FileHash .\vein-<version>-windows-x86_64.zip -Algorithm SHA256).Hash
# compare against the matching line in SHA256SUMS
```

A checksum proves the archive matches what the packager hashed; it
does not prove who packaged it. Until signed releases exist, only
trust archives from the project's own release page, and check the
hash there rather than a hash shipped beside an untrusted copy.

## Installing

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
