<div align="center">

# 🩸 vein.code

### Vein — the lightweight agentic IDE written in Blood

**Code flows. Agents assist. Nothing ships without your say-so.**

[![Blood 0.0.23](https://img.shields.io/badge/Blood-0.0.23-8b0000?style=flat-square)](https://github.com/anomalyco/blood)
[![Status: v0.1 in development](https://img.shields.io/badge/status-v0.1%20in%20development-b91c1c?style=flat-square)](#status)
[![Platforms](https://img.shields.io/badge/Windows%20·%20Linux%20·%20macOS-1a0505?style=flat-square)](#platforms)
[![License: MIT](https://img.shields.io/badge/license-MIT-450a0a?style=flat-square)](LICENSE)

[Website](https://californiaalmonds.github.io/vein-code/) ·
[Architecture](docs/architecture.md) ·
[Ship or Slop](https://www.youtube.com/@ShipOrSlopAI)

```text
                    ╲  │  ╱
                 ──── ● ────      one editor
                    ╱  │  ╲       one agent
                  ╱    │    ╲     zero Electron
```

</div>

---

## What is Vein?

Vein is a lightweight code editor with an agentic AI panel, in the spirit of
Zed and VS Code — but written in [Blood](https://github.com/anomalyco/blood),
the pre-alpha systems language from the OpenCode team, and rendered as a native
GPU window. No Electron. No web wrapper. One small native binary per platform.

The agent works *with* you, not instead of you: it sees the file you're
editing, proposes changes as a diff, and **nothing is written or run until you
approve it**. Your code, your keys, your call.

> [!WARNING]
> **Vein is early.** v0.1 is in active development and Blood itself is
> pre-alpha (0.0.23, no backward compatibility promised before 1.0). Expect
> sharp edges. Do not use Vein — or Blood's unaudited crypto/TLS — in
> production yet.

## Status

🩸 **v0.1 — in development, building in public.**

| Piece | State |
| --- | --- |
| Workspace scaffold, architecture, API contract | ✅ done |
| Blood `ui` spike (typecheck + headless test) | ✅ verified |
| Core logic: buffer, file tree, search, diff/patch, path guard | 🔨 building |
| Native shell: tabs, editor surface, command palette | 🔨 building |
| Agent panel (BYOK, diff apply/reject) | 🔨 building |
| Run panel + git panel | 🔨 building |
| CI builds: Windows / Linux / macOS | 🔨 building |
| First release | ⏳ after v0.1 verification |

Progress is tracked in [STATUS.md](STATUS.md) and built in public on
[Ship or Slop](https://www.youtube.com/@ShipOrSlopAI).

## v0.1 scope

- **Editor** — open a workspace folder, file tree, tabs, multiline editing,
  dirty indicators, save, find in file, syntax highlighting, quick file switch.
- **Command palette** — keyboard-first actions, like you'd expect.
- **Agent panel** — bring your own key (any OpenAI-compatible endpoint).
  Chat with the current file/selection as context; proposed edits arrive as a
  diff you apply or reject. Agent-proposed commands are shown verbatim and run
  only on explicit approval, confined to your workspace.
- **Run panel** — run a command in the workspace, see stdout/stderr/exit code.
- **Git panel** — branch, changed files, diff view.

### Why Vein owns its buffer

Blood's `ui` editor widget can't yet expose edited text back to the app
(verified in 0.0.23), and an IDE that can't read its own buffer can't save
files. So Vein owns its buffer and renders visible lines itself — which also
gives real per-span syntax highlighting. Details in
[docs/architecture.md](docs/architecture.md).

## Platforms

| Platform | Notes |
| --- | --- |
| **Linux** x86-64 / arm64 | Native window needs Clang ≥ 19, Vulkan, `wgpu-native` v29, Wayland/XCB dev packages |
| **macOS** Apple Silicon | macOS 15+, Xcode Command Line Tools ≥ 16.3 |
| **Windows** 10/11 x86-64 | Experimental upstream in Blood (Win32 / Direct3D 12 / DirectWrite) |

v0.1 binaries will be unsigned/unnotarized. We'll say exactly what CI proves
per platform — nothing more.

## Build from source

You need the Blood 0.0.23 toolchain. Then:

```sh
git clone https://github.com/californiaAlmonds/vein-code.git
cd vein-code
blood check
blood test
blood run vein.main -- /path/to/your/project
```

> Build instructions will firm up as v0.1 lands; see
> [docs/architecture.md](docs/architecture.md) for verified toolchain facts,
> including the Linux compiler-wrapper workaround this repo ships.

## Agent setup (BYOK)

Vein never ships with anyone's API key. Configure your own endpoint:

```sh
export VEIN_AGENT_BASE_URL="https://api.openai.com/v1"   # any OpenAI-compatible API
export VEIN_AGENT_MODEL="your-model"
export VEIN_AGENT_API_KEY="…"                            # yours, stays on your machine
```

Keys live only in your environment or local config outside this repo — never
in the repo, the site, logs, or videos.

## Security model

- 🩸 The agent **never silently writes files or runs commands**. Every
  mutation is a diff you apply; every command is shown and approved.
- Writes are confined to the opened workspace; path-traversal and symlink
  escapes are rejected where detectable.
- Transport is HTTPS via system `curl` in v0.1 (Blood's TLS is unaudited
  upstream), with the key passed via stdin config — never in argv, never
  logged.

## Roadmap

- **v0.1** — editor, palette, agent diffs, run + git panels, CI artifacts.
- **v0.2** — LSP support, real terminal, themes, settings UI.
- **Later** — extensions, debugger, multi-root workspaces, streaming agent
  replies, signed/notarized releases.

## Independent project

Vein (vein.code) is an independent IDE project. It is not affiliated with
Anomaly (Blood's authors) or with other projects named "Vein" in the Blood
ecosystem. Built in public; feedback and issues welcome.

## License

[MIT](LICENSE) © Deepak Kumar

---

<div align="center">

🩸 **vein.code** — *code flows through it*

</div>
