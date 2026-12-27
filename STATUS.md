# Vein — status

Updated: 2026-12-28 (coordinator run). Directory: `~/workspace/vein-code`.
Name: **Vein**, brand **vein.code**. Repo: `californiaAlmonds/vein-code`
(public, created by parent agent 2026-12-28; blood-themed README + LICENSE +
site + Pages workflow pushed by parent — do not overwrite those files).
Domain purchase **skipped** by Deepak (not free); site on **GitHub Pages**:
https://californiaalmonds.github.io/vein-code/ (Vercel connected but unused
for this site).

## Verified so far

- Blood 0.0.23 toolchain works on this VM; `ui` dep fetches at the release
  tag (same snapshot as local reference copy).
- README counter `ui` app: `blood check` ok; headless FakeShell test passes
  with `BLOOD_CC=scripts/blood-cc` (see docs/architecture.md).
- `v.editor` cannot expose edited text to the app in 0.0.23 → Vein owns its
  buffer and renders it (documented decision).

## CI / docs / shorts (done 2026-12-28, uncommitted — coordinator integrates)

- `.github/workflows/ci.yml`: matrix ubuntu-latest / macos-latest
  (Apple Silicon) / windows-latest. Installs Blood 0.0.23 from official
  `anomalyco/blood` v0.0.23 release assets with SHA-256 pinned from
  bloodshot `scripts/install-toolchain.sh` (Linux/macOS tar.gz =
  `blood`+`std-store/` at archive root; Windows zip =
  `bin/blood.exe`+`share/blood/std-store/`), cached via actions/cache.
  Linux: clang≥19 attempt + Wayland/XCB/xkbcommon/FreeType/HarfBuzz/
  Fontconfig/Vulkan dev pkgs + wgpu-native v29.0.1.1 via VEIN_CLANG
  wrapper under `BLOOD_CC=scripts/blood-cc`. Each OS: `blood check`,
  headless `blood test core/`, `blood build vein.main --release`,
  artifact `vein-linux`/`vein-macos`/`vein-windows` + UNSIGNED.txt
  (unsigned/unnotarized). Windows job `continue-on-error` (upstream
  `ui` experimental) but runs the same steps. YAML parses locally;
  first real Actions run is the verification — TODO-verify comments in
  the file cover clang-19 availability on ubuntu-latest, exact XCB dev
  pkgs, wgpu archive SHA pinning, macOS CLT ≥16.3 on runner, Windows
  LLVM/wgpu asset name + WGPU_HOME contract.
- `CONTRIBUTING.md` (per-OS setup, blood-cc rationale, security rules:
  approval-first agent, workspace confinement, no secrets, core purity),
  `docs/roadmap.md` (v0.1 scope, v0.2+ LSP/extensions/debugger/PTY
  `ui.terminal`/streaming SSE/multi-root/themes/signed builds/
  auto-update, explicit non-goals), `docs/site-notes.md` (domain
  skipped, GitHub Pages https://californiaalmonds.github.io/vein-code/,
  canonical URL configurable, real-screenshots-only rule; no site files
  touched by this workstream).
- `docs/shorts-plan.md`: Ship or Slop 3-episode arc. Ep1 hook/title:
  "The editor widget couldn't read my own text" (SharedDocument private
  `doc`, no accessor — real source evidence), full script + shot list
  ready once v0.1 verified; ep2 v0.1 no-cuts demo, ep3 agent
  proposes/human approves diff. Natural either/or endings, SHIP (lime)/
  SLOP (violet) stamps on screen only, honest AI disclosure, blind QA
  gate, no upload now.
- `scripts/build.sh` + `scripts/build.ps1`: locate blood
  (BLOOD_BIN → PATH → bloodshot `.toolchain` fallback, documented),
  BLOOD_CC on Linux, check + core tests + build to `dist/`.
  `bash -n` clean; build.ps1 not parser-verified (no pwsh on VM).

## In progress

- Core logic, app shell, agent/run/git layer — parallel workstreams,
  integration by coordinator. CI/docs/shorts above await commit + first
  Actions run.

## Blocked / needs Deepak

- Nothing on naming/domain: Vein / vein.code, domain skipped, GitHub Pages.
- No YouTube upload this run; shorts publish after v0.1 verification + blind QA.
- Later: signed/notarized builds, domain if he revisits, release approval.
