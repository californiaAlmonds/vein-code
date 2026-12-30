<div align="center">

<img src="assets/banner.svg" alt="vein.code — the lightweight agentic IDE being built in Blood. Code flows, agents assist, you approve." width="880">

[![Blood 0.0.23](https://img.shields.io/badge/Blood-0.0.23-8b0000?style=flat-square&labelColor=1a0505)](https://github.com/anomalyco/blood)
[![Status: v0.1 in development](https://img.shields.io/badge/status-v0.1%20in%20development-b91c1c?style=flat-square&labelColor=1a0505)](#status)
[![License: MIT](https://img.shields.io/badge/license-MIT-8b0000?style=flat-square&labelColor=1a0505)](LICENSE)

[Website](https://californiaalmonds.github.io/vein-code/) ·
[Architecture](docs/architecture.md) ·
[Ship or Slop](https://www.youtube.com/@ShipOrSlopAI)

</div>

## What is Vein?

Vein is being built as a lightweight code editor with an agentic AI panel, in
the spirit of Zed and VS Code — but written in
[Blood](https://github.com/anomalyco/blood), the pre-alpha systems language by
Anomaly, and designed to render as a native GPU window. No Electron. No web
wrapper.

The agent is designed to work *with* you, not instead of you: it will see the
file you're editing, propose changes as a diff, and **nothing will be written
or run until you approve it**. Your code, your keys, your call.

> [!WARNING]
> **Vein is early.** v0.1 is in active development and Blood itself is
> pre-alpha (0.0.23, no backward compatibility promised before 1.0). Expect
> sharp edges. Do not use Vein — or Blood's unaudited crypto/TLS — in
> production yet.

## Status

**v0.1 — in development, building in public. Not released; no binaries yet.**

Core and agent code is written locally; QA fixes and integration are in
progress (`main` is branch-protected, so code lands via pull request). The CI
workflow is written, with its first run still pending. Independent QA found
v0.1 not ready yet, so there is nothing to download and a fresh clone is not
runnable yet.

| Piece | State |
| --- | --- |
| Workspace scaffold, architecture, API contract | Done |
| Blood `ui` spike (typecheck + headless test) | Verified |
| Core logic: buffer, file tree, search, diff/patch, path guard | Written locally; QA fixes + integration in progress |
| Agent layer (BYOK, diff apply/reject) | Written locally; QA fixes + integration in progress |
| CI: Windows / Linux / macOS | Workflow written; first run pending |
| Native shell: tabs, editor surface, command palette | Building; QA fixes in progress |
| Run panel + git panel | Building |
| First release | After v0.1 verification |

Built in public on [Ship or Slop](https://www.youtube.com/@ShipOrSlopAI).

## v0.1 scope

What v0.1 is being built to include:

- **Editor** — open a workspace folder, file tree, tabs, multiline editing,
  dirty indicators, save, find in file, find in files (Ctrl/Cmd+Shift+F),
  go to line (Ctrl/Cmd+G),
  syntax highlighting, quick file switch.
- **Command palette** — keyboard-first actions, like you'd expect.
- **Agent panel** — bring your own key (any OpenAI-compatible endpoint).
  Chat with the current file/selection as context; proposed edits will arrive as a
  diff you apply or reject. Agent-proposed commands are shown verbatim and run
  only on explicit approval (see the security model — approval is not a
  sandbox).
- **Run panel** — run a command in the workspace, see stdout/stderr/exit code;
  commands are killed after a 60s deadline (synchronous, no mid-run cancel yet).
- **Git panel** — branch, changed files, diff view.

### Why Vein owns its buffer

Blood's `ui` editor widget can't yet expose edited text back to the app
(verified in 0.0.23), and an IDE that can't read its own buffer can't save
files. So Vein is being built to own its buffer and render visible lines itself —
which also gives real per-span syntax highlighting. Details in
[docs/architecture.md](docs/architecture.md).

## Architecture

<div align="center">
  <img src="assets/architecture.svg" alt="Vein architecture: vein.core pure logic feeds the native vein app shell; the bring-your-own-key agent connects through it, and an approval gate sits before anything is written" width="720">
</div>

Pure logic lives in `core/` (`vein.core`, no host access); the native shell
in `app/` owns host effects; the agent is bring-your-own-key. Full detail in
[docs/architecture.md](docs/architecture.md).

## Platforms

Vein targets the platforms below. Only what CI actually proves will be claimed
per platform — nothing more.

| Platform | Notes |
| --- | --- |
| **Linux** x86-64 | Native window needs Clang ≥ 19, Vulkan, `wgpu-native` v29, Wayland/XCB dev packages |
| **macOS** Apple Silicon | Xcode Command Line Tools ≥ 16.3 |
| **Windows** | Experimental upstream in Blood (Win32 / Direct3D 12 / DirectWrite) |

v0.1 builds will be unsigned/unnotarized.

## Build from source

**Not runnable from a fresh clone yet.** The v0.1 code is landing via pull
request; this section describes the build once it has landed.

You will need the [Blood 0.0.23 toolchain](https://github.com/anomalyco/blood)
installed. Then:

```sh
git clone https://github.com/californiaAlmonds/vein-code.git
cd vein-code

# Linux:
BLOOD_CC=scripts/blood-cc blood check
BLOOD_CC=scripts/blood-cc blood test

# macOS / Windows:
blood check
blood test
```

On Linux, commands that compile the `ui` host C need Vein's compiler wrapper:
prefix them with `BLOOD_CC=scripts/blood-cc` (see
[docs/architecture.md](docs/architecture.md) for why the wrapper exists).
Run/launch instructions will be added once the app shell is verified working.

## Agent setup (BYOK)

The approval flow v0.1 is being built around:

1. **You prompt** — current file and selection go as context.
2. **The agent replies** — chat and/or a proposed edit.
3. **You review the diff** — apply or reject it.
4. **Only then, disk** — rejecting writes nothing. Proposed commands are
   shown verbatim and run only on approval.

Vein never ships with anyone's API key. Once v0.1 lands, configure your own endpoint:

```sh
export VEIN_AGENT_BASE_URL="https://api.openai.com/v1"   # any OpenAI-compatible API
export VEIN_AGENT_MODEL="your-model"
export VEIN_AGENT_API_KEY="…"                            # yours, stays on your machine
```

Keys live only in your environment or local config outside this repo — never
in the repo or the site.

## Security model

- The agent is designed to **never silently write files or run commands**.
  Every mutation is a diff you apply; every command is shown verbatim for your
  explicit approval.
- **Approved commands are not sandboxed.** They will start
  in the workspace directory but run with your user privileges and can reach
  anything your account can. Read every command before approving it —
  approval is the only gate.
- Vein's own file writes are designed to be confined to the opened
  workspace; path-traversal and symlink escapes are rejected
  where detectable.
- Agent transport uses the system `curl` in v0.1 (Blood's TLS is
  unaudited upstream). The request body and a curl config file carrying the
  `Authorization` header are written to OS temp files created exclusively
  (`O_EXCL`) with mode `0600` and deleted after the call; the key is never
  passed in argv and Vein does not log it. HTTPS is enforced — plain HTTP
  is accepted only for `127.0.0.1`/`localhost` (local model servers), with
  an exact host boundary. Residual risk, stated plainly: the temp config
  briefly exists on disk (owner-only `0600` on POSIX; temp-dir ACLs on
  Windows), so a sufficiently privileged or same-user local process could
  still read it in that window.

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

<div align="center">

**vein.code** — *code flows through it*

</div>
