# Vein architecture — verified Blood facts (2026-12-28)

Vein (brand: **vein.code**) is a lightweight code + agentic-AI IDE written in
Blood, targeting Windows, Linux and macOS. It is an independent project, not
affiliated with Anomaly (Blood's authors) or with other projects named "Vein"
in the Blood ecosystem (a UI framework, a headless browser, a
Python-syntax-to-Blood language, a macOS file manager). The differentiator in
all copy: *Vein — the lightweight agentic IDE written in Blood*.

## Verified toolchain facts

- Blood **0.0.23** (pre-alpha), pinned in `workspace.blood`. Local toolchain:
  `~/workspace/bloodshot/.toolchain/blood-0.0.23-f3fc22cb0/bin/blood`.
- `blood new`, `check`, `test`, `pkg add ui` all work on this Linux VM.
  `.Blood` deps fetch at the compiler's release tag; `ui` resolved to
  `f3fc22cb0bea`, the same snapshot as the local bloodshot `pkg/ui` copy, so
  that copy is an accurate API reference.
- A `ui` counter app from the README **typechecks** (`blood check` ok) and its
  headless `ui.FakeShell` test **passes**, but only with a compiler wrapper on
  this VM: Blood compiles the Linux UI host C with strict C23, which disables
  GNU inline asm used by `UI_LINUX_DEP_LIB` (`.deplibs`). Workaround:
  `BLOOD_CC=scripts/blood-cc` where the wrapper strips a bare `--` from the
  argument list and appends `-fgnu-inline-asm` (flag order matters: Blood
  passes a `--` separator, so a naive wrapper fails). See `scripts/blood-cc`.
- Linux native window needs: Clang ≥19, Vulkan driver, `wgpu-native` v29, and
  Wayland/XCB/xkbcommon/FreeType/HarfBuzz/Fontconfig dev packages. Without
  the renderer, `ui.run` returns `2`. Headless tests do not need it.
- macOS needs Xcode CLT ≥16.3 (Apple Silicon). Windows is **experimental**
  upstream (Win32/D3D12/DirectWrite). v0.1 binaries are unsigned/unnotarized.

## The editor decision (important)

Blood `ui` has a multiline editor widget, `v.editor(key, label, doc, owner)`
over `ui.SharedDocument`. **But the app cannot read the edited text back:**
in 0.0.23, `SharedDocument.doc` is private and there is no public
`text()`/`rev()` accessor (only `new`, `mount`, `session`, `position`,
`pane_live` — verified in `pkg/ui/editor.blood`). An IDE that cannot read its
own buffer cannot save files, so `v.editor` is unusable as the primary editor
until upstream exposes the document.

**Decision:** Vein owns its buffer (`vein.core.Buffer`) and renders it itself:
visible lines only, mono font (`ui.FACE_MONO`), per-span colored text for
syntax highlighting, caret/selection as styled segments. Input arrives via
`v.on_input` (`InputKind.Text` for printable/IME text, `InputKind.Key` for
named keys and shortcut chords, `Down` for click-to-place-caret). This gives
full control of save/dirty/find/agent-context and real syntax highlighting,
at the cost of reimplementing caret/selection/scroll basics (bounded for
v0.1: line-based rendering, no soft wrap, no IME composition display).

Revisit if upstream adds a `SharedDocument` text accessor — the core buffer
API is shaped so the shell could swap renderers.

## Layout

- `core/` — package `vein.core`, `caps: []`. Pure logic, headless tests:
  buffer/edit ops + undo, file-tree model, find/search, fuzzy match, syntax
  lexer (spans), unified-diff generation + patch apply/reject, path-traversal
  guard, agent config parsing, OpenAI-compatible request building + response
  parsing, branding constants.
- `app/` — package `vein`, entry `vein.main`. Native `ui` shell: window,
  file tree, tabs, editor surface, command palette, find bar, agent panel,
  run panel, git panel. All host effects live here: fs read/write (guarded to
  the workspace), process execution (user-entered or explicitly approved
  only), env/config for the agent key.
- `site/` — static showcase site (no framework), deployable to Vercel or
  GitHub Pages. Canonical domain configurable (pending Deepak's choice:
  `veincode.dev` recommended, `vein.codes` also available).
- `docs/` — this file, roadmap, shorts plan.

## Agent design (BYOK, approval-first)

- Config: base URL + model + API key from env (`VEIN_AGENT_BASE_URL`,
  `VEIN_AGENT_MODEL`, `VEIN_AGENT_API_KEY`) or a local config file outside
  the repo (`~/.config/vein/config.toml`-style key=value; never committed).
- Transport v0.1: HTTPS via the system `curl` (ships with Windows 10+,
  macOS, and most Linux). The API key is passed via curl's stdin config
  (`-K -`), never in argv, never logged. Rationale: Blood's `http`/`tls`
  packages are pre-alpha/unaudited upstream; curl is the honest, auditable
  transport for v0.1. Streaming is therefore **not** in v0.1 (request/response
  with a busy indicator); revisit with `http` SSE later.
- The agent receives the current file (and selection if any) as context and
  replies with chat text and/or a proposed edit in a fenced block. Proposed
  edits render as a diff preview; nothing is written until the user clicks
  Apply. Agent-proposed commands are shown verbatim and run only on explicit
  Approve, confined to the workspace directory. All file writes pass the
  path-traversal guard.

## Security model

- Agent never silently writes files or runs commands. Every mutation is a
  diff the user applies; every command is shown and approved.
- Writes are confined to the opened workspace (normalized path must stay
  under the workspace root; `..`, absolute escapes and symlink escapes are
  rejected where detectable).
- API keys live only in env/local config outside the repo; never in the
  repo, site, logs, or videos.
- Run panel executes exactly what the user typed, in the workspace, showing
  stdout/stderr/exit code. It is a command runner, not a full PTY terminal
  in v0.1 (`ui.terminal` exists upstream; evaluate for v0.2).

## Branding

Single source: `core/branding.blood` (`NAME`, `BRAND`, `TAGLINE`, `VERSION`).
Rename = edit that file + package names. Directory: `~/workspace/vein-code`.
Repo (when created): `californiaAlmonds/vein-code`, public, MIT.
