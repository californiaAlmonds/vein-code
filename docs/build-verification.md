# Vein build verification

> **Historical snapshot (2026-12-28).** This document records one
> verification run from 2026-12-28, when the core suite had 57
> tests. It is kept as a dated record of that run and is **not**
> the current state of the project: test counts, features, and
> build results below are superseded by [STATUS.md](../STATUS.md)
> and by CI on `main`. Do not cite the numbers here as current.

Run: 2026-12-28, approx. 04:32–04:41 IST (2026-12-27 23:02–23:11 UTC),
on this Linux VM only. Each command below was run once.

## Environment and snapshot warning

- OS: Ubuntu 24.04.5 LTS, x86_64 (`Linux htch-runtime 7.0.0-58-generic`).
- Toolchain: `~/workspace/bloodshot/.toolchain/blood-0.0.23-f3fc22cb0/bin/blood`
  (Blood 0.0.23).
- `package.lock` (2,250 bytes, mtime 2026-12-27 23:02:17 UTC) locks `ui`
  (and the other Blood deps) at commit
  `f3fc22cb0beab5bef698feaf274a7d472deb61af`.
- **The working tree was changing under this verification.** Another worker
  was writing `app/main.blood` concurrently:
  - From the start of this run through the end of the build and the
    `--version`/`--help`/`ldd` checks, `app/main.blood` was stable:
    58,203 bytes, mtime 2026-12-27 23:02:47 UTC (04:32:47 IST), unchanged
    at every check in that window. The test / check / build results below
    apply to that snapshot.
  - By the end of the lint run it had changed: 56,248 bytes, mtime
    2026-12-27 23:10:27 UTC (04:40:27 IST), and new files
    (`app/host_tests.blood`, `app/theme.blood`, `core/search.blood`,
    `assets/`) had appeared. The lint failure below is against that later,
    mid-edit snapshot. **The check/build pass therefore does not prove the
    tree as it stood after 04:40 IST still checks or builds** — that needs a
    re-run once the app-shell worker settles.

## Results

| # | Command (from `~/workspace/vein-code`) | Exit | Wall time | Tail of output |
|---|---|---|---|---|
| 1 | `~/workspace/bloodshot/.toolchain/blood-0.0.23-f3fc22cb0/bin/blood test core/` | 0 | 35.967s (user 6.114s, sys 0.986s) | `ok listed=0 picked=57 executed=57 passed=57 failed=0 skipped=0 refused=0` |
| 2 | `BLOOD_CC=$PWD/scripts/blood-cc ~/workspace/bloodshot/.toolchain/blood-0.0.23-f3fc22cb0/bin/blood check` | 0 | 1m39.898s (user 23.737s, sys 1.622s) | `ok: check` |
| 3 | `BLOOD_CC=$PWD/scripts/blood-cc ~/workspace/bloodshot/.toolchain/blood-0.0.23-f3fc22cb0/bin/blood build vein.main -o /tmp/vein-bin` | 0 | 4m30.081s (user 1m4.778s, sys 4.396s) | `ok: built vein.main -> /tmp/vein-bin` |
| 4 | `timeout 10 /tmp/vein-bin --version` | 0 | <1s (with #5/#6) | `vein.code 0.1.0 — The lightweight agentic IDE written in Blood` |
| 5 | `timeout 10 /tmp/vein-bin --help` | 0 | <1s (with #4/#6) | see verbatim output below |
| 6 | `ldd /tmp/vein-bin` | 0 | <1s (with #4/#5) | see dynamic dependencies below |
| 7 | `timeout 110 ~/workspace/bloodshot/.toolchain/blood-0.0.23-f3fc22cb0/bin/blood lint` | **1** | 41.875s (user 5.912s, sys 0.796s) | load error, verbatim below |

Notes:

- Command 1: all 57 core tests executed and passed; none skipped or refused.
- Command 2: whole-workspace `blood check` passed on the 58,203-byte
  `app/main.blood` snapshot, using the `scripts/blood-cc` wrapper
  (see `docs/architecture.md` for why the wrapper is needed on Linux).
- Command 3: build passed on the same snapshot. The command as specified
  had **no `--release` flag**, so the size below is for this build mode;
  CI's `--release` build may differ. No GUI was launched.
- Command 7 (lint): did not pass, and produced no warnings summary.
  Output was 4 lines, 0 of them matching `warn` — so the warnings count is
  **not established** (lint failed at load before reporting any). Verbatim:

  ```
  [load] rejected unbound_name: root_style (app/main.blood) at app/main.blood:980:57
     --> app/main.blood:980:57
      |
  980 |     v.stack("root", ui.Box { w: .Fill, h: .Fill, style: root_style }) { mut v =>
  ```

  This is the mid-edit app shell (see snapshot warning), not a result
  against the snapshot that passed check/build. It was recorded, not fixed,
  per instructions.

`--help` output, verbatim:

```
Usage: vein [WORKSPACE_FOLDER]
       vein --version | --help
       vein --check-workspace <dir>

Vein (vein.code) — The lightweight agentic IDE written in Blood.
Opens WORKSPACE_FOLDER (default: current folder) in the IDE.
```

## Binary

- `ls -lh /tmp/vein-bin`: `-rwxrwx--- 1 root root 2.1M`
- Exact size: **2,160,424 bytes = 2.16 MB (2.06 MiB)**. That is the actual
  measured size of this build; it is the only evidence behind any
  "lightweight" claim, and it excludes the system libraries below.
- `file /tmp/vein-bin`: `ELF 64-bit LSB pie executable, x86-64, version 1
  (SYSV), dynamically linked, interpreter /lib64/ld-linux-x86-64.so.2, for
  GNU/Linux 3.2.0, stripped`
- Built at 2026-12-27 23:09:44 UTC. The binary lives in `/tmp` (ephemeral,
  not committed).

### Dynamic dependencies (`ldd`)

The binary is **not** static or self-contained. Directly notable libraries
(all resolved on this VM):

- `libwayland-client.so.0`, `libxcb.so.1`, `libxkbcommon.so.0` (windowing/input)
- `libharfbuzz.so.0`, `libfontconfig.so.1`, `libfreetype.so.6` (text/fonts)
- `libm.so.6`, `libc.so.6`, `/lib64/ld-linux-x86-64.so.2`

Transitive libraries also resolved: `libffi.so.8`, `libXau.so.6`,
`libXdmcp.so.6`, `libglib-2.0.so.0`, `libgraphite2.so.3`, `libexpat.so.1`,
`libz.so.1`, `libbz2.so.1.0`, `libpng16.so.16`, `libbrotlidec.so.1`,
`libbsd.so.0`, `libpcre2-8.so.0`, `libbrotlicommon.so.1`, `libmd.so.0`.

Portability note: running this binary on another Linux machine requires
those libraries (and a compatible glibc) to be present there; that has not
been tested on any other machine or distro.

## wgpu / actual window: NOT verified

- `ls /usr/local/lib/libwgpu* ~/.local/wgpu-native`:
  both `No such file or directory`.
- `ldconfig -p | grep -i wgpu`: no match.

So this VM has **no wgpu-native installed**. Per `docs/architecture.md`,
a real Linux window needs Clang ≥19, a Vulkan driver, `wgpu-native` v29 and
the Wayland/XCB/xkbcommon/FreeType/HarfBuzz/Fontconfig dev packages, and
without the renderer `ui.run` returns `2`. Combined with the instruction
not to launch the GUI, this means: **the binary starts far enough to answer
`--version`/`--help`, but opening an actual IDE window has not been
verified anywhere yet.**

## Working-tree state

Branch `main`, HEAD `58f2830 Add blood-themed README, MIT license, showcase
site, Pages workflow` (previous: `99d3af9 Scaffold Vein (vein.code):
workspace, architecture, API contract`).

`git status --short` at the end of the lint run (before this file was added;
this file adds one more untracked entry, `docs/build-verification.md`):

```
 M README.md
 M STATUS.md
 M site/index.html
?? .github/workflows/ci.yml
?? CONTRIBUTING.md
?? app/agent_panel.blood
?? app/host.blood
?? app/host_tests.blood
?? app/main.blood
?? app/theme.blood
?? assets/
?? core/agent_core.blood
?? core/agent_tests.blood
?? core/branding.blood
?? core/buffer.blood
?? core/diff.blood
?? core/lexer.blood
?? core/paths.blood
?? core/search.blood
?? core/tree.blood
?? docs/roadmap.md
?? docs/shorts-episode1-pack.md
?? docs/shorts-plan.md
?? docs/site-notes.md
?? package.lock
?? scripts/build.ps1
?? scripts/build.sh
```

In other words, almost everything verified here is uncommitted working-tree
state from parallel workstreams, not a committed revision.

### Line counts (drift during the run is itself evidence of parallel edits)

At the start (~04:32 IST): `core/` 2,478 `.blood` lines / 9 files;
`app/` 2,156 `.blood` lines / 4 files; `scripts/` 173 lines / 3 files;
`docs/` 771 lines / 6 files; `site/` 46 lines / 1 file;
`.github/` 358 lines / 2 files.

At 04:40 IST, after the concurrent edits landed: `core/` 2,977 `.blood`
lines / 10 files; `app/` 2,899 `.blood` lines / 6 files; `assets/` 12 files.
Per-file at that moment:

```
 277 core/agent_core.blood     279 app/agent_panel.blood
 109 core/agent_tests.blood    341 app/host.blood
  24 core/branding.blood       412 app/host_tests.blood
 762 core/buffer.blood        1473 app/main.blood
 332 core/diff.blood            11 app/package.blood
 481 core/lexer.blood          383 app/theme.blood
   8 core/package.blood
 226 core/paths.blood
 499 core/search.blood
 259 core/tree.blood
```

## Per-platform honesty

- **Linux (x86_64, Ubuntu 24.04.5, this VM): verified only to the extent
  above** — 57/57 core tests pass, whole-workspace check passes, binary
  builds (2,160,424 bytes, dynamically linked), `--version`/`--help` work.
  Actual window/GUI: not verified (no wgpu on this VM, GUI not launched).
  Other distros/architectures: not verified.
- **macOS: NOT verified.** No Mac was available; nothing here ran on macOS.
  Upstream requires Xcode CLT ≥16.3 (Apple Silicon). CI is written but has
  not had its first real Actions run (per `STATUS.md`).
- **Windows: NOT verified.** Nothing here ran on Windows. Upstream `ui` on
  Windows is experimental (Win32/D3D12/DirectWrite); the CI Windows job is
  `continue-on-error` for that reason. CI has not run yet.
- v0.1 binaries are unsigned/unnotarized on all platforms.

## What CI must still prove

Per `.github/workflows/ci.yml` as described in `STATUS.md`, the first real
Actions run still has to prove, on each of ubuntu-latest / macos-latest
(Apple Silicon) / windows-latest:

1. Blood 0.0.23 installs from the official release assets with the pinned
   SHA-256, in each OS's archive layout.
2. `blood check` passes on the committed tree (not a mid-edit snapshot).
3. Headless `blood test core/` passes.
4. `blood build vein.main --release` produces the `vein-linux` /
   `vein-macos` / `vein-windows` artifacts (with UNSIGNED.txt), and their
   actual sizes.
5. Linux specifics: clang ≥19 availability on ubuntu-latest, the exact
   Wayland/XCB/xkbcommon/FreeType/HarfBuzz/Fontconfig/Vulkan dev packages,
   wgpu-native v29.0.1.1 acquisition (incl. SHA pinning) and the
   `VEIN_CLANG`/`BLOOD_CC=scripts/blood-cc` wrapper path.
6. macOS specifics: runner Xcode CLT ≥16.3.
7. Windows specifics: LLVM/wgpu asset name and the `WGPU_HOME` contract —
   knowing this job is allowed to fail (`continue-on-error`) while upstream
   is experimental, so a green workflow alone won't prove Windows.

Beyond CI as written, still unproven everywhere: launching a real window
with the wgpu/Vulkan renderer and using the IDE in it, `--version`/`--help`
smoke tests of the CI-built artifacts, and running a built binary on a
machine other than the one that built it.

## Blockers / open items from this run

1. **Current tree state unknown:** after 04:40 IST the app shell was
   mid-edit and `blood lint` failed at load with
   `unbound_name: root_style` at `app/main.blood:980:57`. Check/build/lint
   need one clean re-run on the settled, committed tree.
2. **No wgpu on this VM** — GUI/window unverified; `ui.run` would return `2`
   without the renderer.
3. **macOS and Windows unverified** — CI pending its first run; Windows
   experimental upstream.
4. **Dynamic linking** — the 2.16 MB binary depends on system
   Wayland/XCB/font libraries being present on the target machine.
