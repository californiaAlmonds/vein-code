# Contributing to Vein

**Vein — the lightweight agentic IDE written in Blood** (brand: vein.code).
An independent project, not affiliated with Anomaly (Blood's authors) or
with other projects named "Vein" in the Blood ecosystem.

> **Honest pre-alpha note:** Blood is at **0.0.23 (pre-alpha)** and
> Vein is at **0.3.0-dev, a development prerelease** (no production
> release yet). APIs will break, the Windows `ui` backend is experimental
> upstream, and binaries are unsigned /
> unnotarized. Expect to read compiler errors creatively. Issues and PRs
> that pin down a Blood limitation with a minimal repro are gold.

Read [docs/architecture.md](docs/architecture.md) first — it records the
verified Blood facts and the big editor decision (Vein owns its buffer
because `ui`'s `SharedDocument` cannot expose edited text in 0.0.23).
[docs/roadmap.md](docs/roadmap.md) says what is and isn't in scope.

## Code layout

| Path | What |
|---|---|
| `core/` | Package `vein.core`, `caps: []`. Pure logic, headless tests: buffer/edit ops + undo, file-tree model, find-in-file + workspace-search core (`search.blood`, wired into the shell's find-in-files panel), fuzzy match, syntax lexer, unified diff + patch apply/reject, path-traversal guard, agent config/request/response handling, branding constants. No fs/process/env/net here — ever. |
| `app/` | Package `vein`, entry `vein.main`. Native Blood `ui` shell: window, file tree, tabs, editor surface, command palette, find-in-file bar, agent panel, run panel, git panel. All host effects live here. |
| `site/` | Static showcase site (GitHub Pages). No framework, no build step. |
| `docs/` | Architecture, roadmap, shorts plan, site notes. |
| `scripts/` | `blood-cc` compiler wrapper (Linux), `build.sh` / `build.ps1` local build helpers. |
| `workspace.blood` | Workspace manifest; pins Blood toolchain `0.0.23`, members `core` + `app`. |

## Dev setup

### 1. Install Blood 0.0.23

Official release assets from
[anomalyco/blood v0.0.23](https://github.com/anomalyco/blood/releases/tag/v0.0.23):

| Platform | Asset | Layout after extract |
|---|---|---|
| Linux x86_64 | `blood-0.0.23-linux-x86_64.tar.gz` | archive root: `blood` + `std-store/` |
| Linux arm64 | `blood-0.0.23-linux-arm64.tar.gz` | archive root: `blood` + `std-store/` |
| macOS arm64 | `blood-0.0.23-macos-arm64.tar.gz` | archive root: `blood` + `std-store/` |
| Windows x86_64 | `blood-0.0.23-windows-x86_64.zip` | `bin/blood.exe` + `share/blood/std-store/` |

Keep the compiler and its `std-store` together in that layout — Blood
finds its standard library relative to the binary. Put the directory
containing `blood` on your `PATH`, or point `BLOOD_BIN` at the binary
(the build scripts honour `BLOOD_BIN`, then `PATH`, then a bloodshot
checkout's `.toolchain/` as a documented fallback).

Linux/macOS example:

```sh
mkdir -p ~/.local/blood-0.0.23/bin
curl -fsSL -o /tmp/blood.tar.gz \
  https://github.com/anomalyco/blood/releases/download/v0.0.23/blood-0.0.23-linux-x86_64.tar.gz
tar -xzf /tmp/blood.tar.gz -C ~/.local/blood-0.0.23/bin
export PATH="$HOME/.local/blood-0.0.23/bin:$PATH"
blood --help
```

(Swap the asset name for your platform. CI verifies SHA-256 of each
asset — see `.github/workflows/ci.yml` for the pinned hashes; do the
same for a manual install.)

### 2. Platform dependencies (Blood `ui` requirements)

| Platform | Needs |
|---|---|
| macOS (Apple Silicon) | Xcode Command Line Tools **≥ 16.3** |
| Linux | **Clang ≥ 19**, a Vulkan driver, **wgpu-native v29**, and dev packages for Wayland, XCB, xkbcommon, FreeType, HarfBuzz, Fontconfig |
| Windows | **Experimental upstream** (Win32 / D3D12 / DirectWrite). LLVM 19+ (`lld-link`, `llvm-ar`, `llvm-dlltool`, compiler-rt), Visual Studio C++ Build Tools (x64), Windows 10/11 SDK, wgpu-native v29 (MSVC x64). Set `BLOOD_CC` to `clang.exe` if LLVM is outside `C:\Program Files\LLVM`. |

Linux (Debian/Ubuntu package names; adapt for your distro):

```sh
sudo apt-get install clang-19 libwayland-dev libxcb1-dev \
  libxcb-render0-dev libxcb-shape0-dev libxcb-xfixes0-dev \
  libxkbcommon-dev libfreetype-dev libharfbuzz-dev \
  libfontconfig1-dev libvulkan-dev unzip
# wgpu-native v29 outside system paths:
mkdir -p ~/.local/opt/wgpu-29
curl -fsSL -o /tmp/wgpu.zip \
  https://github.com/gfx-rs/wgpu-native/releases/download/v29.0.1.1/wgpu-linux-x86_64-release.zip
unzip /tmp/wgpu.zip -d ~/.local/opt/wgpu-29
```

Blood clears `CPATH`/`C_INCLUDE_PATH` when invoking the C compiler, so
wgpu's include/lib paths must reach clang through a wrapper. Vein's
`scripts/blood-cc` execs `$VEIN_CLANG` (default `clang`) and appends
`-fgnu-inline-asm`; point `VEIN_CLANG` at a tiny wgpu wrapper:

```sh
#!/bin/sh
# ~/wgpu-clang — adjust prefix to where you unpacked wgpu-native v29
prefix="$HOME/.local/opt/wgpu-29"
exec clang-19 -DUI_LINUX_HAS_WGPU=1 -I"$prefix/include" \
  -L"$prefix/lib" -Wl,-rpath,"$prefix/lib" "$@"
```

```sh
chmod +x ~/wgpu-clang
export VEIN_CLANG="$HOME/wgpu-clang"
export BLOOD_CC="$PWD/scripts/blood-cc"
```

Without the renderer pieces, headless tests still run; opening a native
window fails (`ui.run` returns `2`).

### 3. Build and test

```sh
# Typecheck the whole workspace (core + app)
blood check

# Headless core tests — no window/GPU needed, any OS
blood test core/

# Build the app binary
blood build vein.main --release -o dist/vein        # Linux/macOS
blood build vein.main --release -o dist/vein.exe    # Windows (PowerShell)
```

On Linux, prefix commands that compile the `ui` host C with the wrapper
(`BLOOD_CC` above), or just use the helper, which does check + core
tests + build into `dist/`:

```sh
./scripts/build.sh          # Linux/macOS
.\scripts\build.ps1         # Windows PowerShell
```

Why the wrapper exists: Blood compiles the Linux UI host C with strict
C23, which disables the GNU inline asm `pkg/ui`'s `UI_LINUX_DEP_LIB`
macro needs (ELF `.deplibs`). `scripts/blood-cc` strips Blood's bare
`--` separator and appends `-fgnu-inline-asm`. Flag order matters — a
naive wrapper fails. Don't "simplify" it without testing a real build.

## Agent configuration (for running the app)

Bring your own key. Config comes from env
(`VEIN_AGENT_BASE_URL`, `VEIN_AGENT_MODEL`, `VEIN_AGENT_API_KEY`) or a
local config file **outside the repo** (`~/.config/vein/config.toml`-style
key=value). Transport is via the system `curl`, hardened in
`app/host.blood` (`agent_ask`): **HTTPS is enforced** — plain HTTP is
accepted only for `http://127.0.0.1` / `http://localhost` with an exact
host boundary (so `http://localhost.evil.example` is refused), URLs
with userinfo are rejected, and newlines/control characters are
rejected in the key, base URL, and model. curl runs with `-q` (no
`~/.curlrc`), a `--proto` allowlist matching the validated scheme, and
`--` before the URL. The request body and a curl config file carrying
the `Authorization` header are written to OS temp files created
exclusively (`CreateNew`/`O_EXCL`) with mode `0600` (Windows: mode
ignored, temp-dir ACLs are the protection) and deleted after the call —
Blood 0.0.23's `std.sys.Command` has no stdin field, so curl's `-K -`
stdin config cannot be fed. The key is never in argv, never logged,
and never echoed in errors; the residual risk is the temp config file
briefly existing on disk in that window.

## Security rules (non-negotiable)

These are the product, not bureaucracy:

1. **Approval-first agent.** The agent never silently writes files or
   runs commands. Every proposed edit is a diff the user applies;
   every proposed command is shown verbatim and runs only on explicit
   Approve. A PR that adds an auto-apply/auto-run path will be rejected.
2. **File-write confinement; commands are not confined.** All of
   Vein's own file writes pass the path-traversal guard: normalized
   path must stay under the opened workspace root; `..`, absolute
   escapes and symlink escapes are rejected where detectable. Don't
   bypass `vein.core` path helpers in `app/`. Commands are a different
   story: run-panel and approved agent commands execute via the shell
   with cwd = workspace root but the user's full privileges — they can
   access the whole filesystem. There is no sandbox; explicit approval
   is the control. Never describe commands as confined/sandboxed in
   code, docs, or UI copy.
3. **No secrets in the repo.** API keys live only in env / local config
   outside the repo — never in code, tests, fixtures, site, logs,
   screenshots or videos. Test fixtures use obviously fake keys.
4. **Core stays pure.** `core/` keeps `caps: []` and `test_caps: []`
   (core tests are pure; don't re-add Env/Fs/Process/Stdio test caps
   without a test that actually needs them). Host effects (fs,
   process, env, net) belong in `app/` only, so core logic stays
   headless-testable on every OS. (`app/` test caps stay broad — host
   tests genuinely need Env/Fs/Process.)
5. **Run panel honesty.** It executes exactly what the user typed (or
   explicitly approved), starting in the workspace directory (cwd
   only — not confined, rule 2), showing stdout/stderr/exit code. No
   hidden shell wrapping that changes what runs. Known current limits to
   keep honest in copy: synchronous execution (UI freezes; agent
   calls up to the 120s curl timeout, run commands killed at 60s,
   no mid-run cancel), no editor clipboard, dirty-quit guard for
   Ctrl/Cmd+Q but not the window close button.

## Pull requests

- One logical change per PR; describe what and why, and note any Blood
  0.0.23 limitation you hit (with repro if you have one).
- `blood check` and `blood test core/` must pass. New core logic needs
  headless tests in `core/`; app-shell changes should say how you
  verified them (OS, Blood version, screenshot if visual).
- CI runs Linux + macOS as gating jobs and Windows as
  continue-on-error (experimental upstream `ui`). Don't make Windows
  greener by deleting the job; make it pass or document why it can't.
- No invented claims in docs/site copy: no benchmarks, user counts,
  testimonials or download numbers we can't source. Vein is a
  0.3.0-dev development prerelease — copy must keep saying so until a
  production release exists.
- Match the branding line exactly where a tagline is needed:
  *Vein — the lightweight agentic IDE written in Blood*, with the
  independent-project disclaimer (not affiliated with Anomaly or other
  Vein projects).

## Licence

MIT — see [LICENSE](LICENSE).
