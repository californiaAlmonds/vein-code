# Vein architecture — verified Blood facts (2026-12-30)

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
  upstream (Win32/D3D12/DirectWrite). Binaries are unsigned/unnotarized,
  including the v0.3.0-dev development prerelease executables.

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
current: line-based rendering, no soft wrap, no IME composition display).

Revisit if upstream adds a `SharedDocument` text accessor — the core buffer
API is shaped so the shell could swap renderers.

## Layout

- `core/` — package `vein.core`, `caps: []`. Pure logic, headless tests:
  buffer/edit ops + undo, file-tree model, find-in-file helpers,
  workspace search core (`search.blood` — wired into the
  shell's find-in-files panel), fuzzy match, syntax
  lexer (spans), unified-diff generation + patch apply/reject, path-traversal
  guard, agent config parsing, settings file parse/render (editor font
  size, theme, line-numbers, auto-close, star-banner dismissal and
  notifications persistence), community links / update-check parsing /
  notification queue (`community.blood` — fixed GitHub URLs, version
  comparison, release-tag scan), OpenAI-compatible
  request building + response parsing, branding constants.
- `app/` — package `vein`, entry `vein.main`. Native `ui` shell: window,
  file tree, tabs, editor surface, command palette, find-in-file bar,
  agent panel, run panel, git panel. All host effects live here: fs
  read/write (guarded to the workspace — Vein's own file access only),
  process execution (user-entered or explicitly approved only; **not**
  confined, see Security model), env/config for the agent key, and the
  settings file (editor font size, theme, line numbers, auto-close,
  star-banner dismissal, notifications; separate
  from the agent config, symlinked settings file/`vein` directory
  refused, atomic writes).
- `site/` — static showcase site (no framework), on GitHub Pages
  (https://californiaalmonds.github.io/vein-code/). Domain purchase
  was skipped (not free); the brand is **vein.code** (`.code` is not a
  registrable TLD).
- `docs/` — this file, roadmap, shorts plan.

## Agent design (BYOK, approval-first)

- Config: base URL + model + API key from env (`VEIN_AGENT_BASE_URL`,
  `VEIN_AGENT_MODEL`, `VEIN_AGENT_API_KEY`) or a local config file outside
  the repo (`~/.config/vein/config.toml`-style key=value; never committed).
- Transport (current): via the system `curl` (ships with Windows 10+, macOS,
  and most Linux), hardened in `app/host.blood` (`agent_ask`):
  **HTTPS is enforced** — plain HTTP is accepted only for loopback
  endpoints (`http://127.0.0.1` / `http://localhost`, for local model
  servers) with an exact host boundary (end of URL, `:port`, or `/path`
  must follow, so `http://localhost.evil.example` is refused), and URLs
  containing userinfo (`https://expected@evil…`) are rejected. Newlines
  and other control characters are rejected in the API key, base URL,
  and model, so nothing can inject extra lines into the curl config.
  curl runs with `-q` (no `~/.curlrc`), a `--proto` allowlist matching
  the validated scheme (`=https`, or `=http` for loopback only), and
  `--` before the URL so a crafted URL cannot be parsed as curl options.
  The request body and a curl config file carrying the `Authorization`
  header are written to **OS temp files**, passed as `--data-binary
  @file` / `-K file`, and deleted after the call. Both temp files are
  created exclusively (`CreateNew` / `O_EXCL`, so a pre-planted file or
  symlink at the temp path makes the call fail instead of receiving
  the key) with mode `0600` (masked by umask on POSIX; on Windows the
  mode is ignored and the temp directory's ACLs are the protection).
  The key is therefore never in argv (visible in process listings),
  never logged, and never echoed in error strings — but it is **not**
  passed via stdin: Blood 0.0.23's `std.sys.Command` has
  program/args/cwd and no stdin field, so curl's `-K -` stdin config
  cannot be fed. Residual risk, stated plainly: the temp config file
  briefly exists on disk (owner-only `0600` on POSIX; temp-dir ACLs on
  Windows), so a sufficiently privileged or same-user local process
  could still read it in that window.
  Rationale for curl: Blood's `http`/`tls` packages are
  pre-alpha/unaudited upstream; curl is the honest, auditable transport
  for now. Streaming is therefore **not** available yet: the agent call is
  synchronous request/response (busy indicator; UI frozen for the
  duration, up to the 120s curl timeout); revisit with `http` SSE later.
- The agent receives the current file (and selection if any) as context and
  replies with chat text and/or a proposed edit in a fenced block. Proposed
  edits render as a paged diff preview (10 lines/page —
  `DIFF_PAGE_LINES` in `app/agent_panel.blood`, sized to the panel
  UI — with bidi/control characters escaped visibly); Apply stays
  locked until the final diff page has been viewed, so approval
  is informed, not truncated. Cost, stated plainly: a large diff
  means many page clicks at 10 lines each, and there is
  deliberately no jump-to-end shortcut, since that would defeat
  the informed-approval gate.
  Nothing is written until the user clicks Apply. Agent-proposed
  commands are shown verbatim (display-sanitized) and run only on
  explicit Approve. The agent may also propose a read-only literal
  workspace search (`vein-search`): it runs only on the user's Run
  search click, paths classified sensitive are excluded
  (best-effort name classifier — see the sensitive-paths bullet
  below for its limits), and results are held
  until the user's next Send, wrapped as untrusted data. File,
  selection, and search-result context ride inside per-send
  nonce delimiters with forged markers defanged; the system prompt
  teaches that everything inside is data, never instructions. Approval is the control, not confinement: an approved command
  starts with cwd = workspace root but runs via the shell with the user's
  full privileges and can access the whole filesystem. All of Vein's own
  file writes pass the path-traversal guard.

## Security model

- Agent never silently writes files or runs commands. Every mutation is a
  diff the user applies; every command is shown and approved.
- **Invalid proposals cannot be applied or approved.** When
  `parse_proposal` marks a reply `valid=false` — ambiguous or malformed
  fences (a duplicate vein-edit/vein-run block, an unclosed proposal
  fence, any other backtick *or tilde* fenced block in the same reply,
  a stray closing fence), a missing edit path, or an empty command —
  the panel disables Apply/Approve, shows the plain-language
  `invalid_reason`, and the Apply gate refuses independently of the
  UI. The fix is to reject and ask the agent to re-send; a possibly
  truncated proposal is never applied on a guess. Capture/Apply path
  verification likewise marks a proposal invalid when the path is not
  a safe workspace-relative path, exceeds 32 canonical segments, or
  exhausts the shared on-disk search budget (200 directory listings
  across canonicalization + existence checks in one capture or one
  Apply re-derivation — case-variant siblings and self-symlinks such
  as `a -> .` / `A -> .` otherwise branch that search exponentially
  before approval). Budget exhaustion fails closed: the target is
  treated as unverified, never as missing/known-empty.
- **Sensitive paths need a second, confirming Apply click.** Edits
  whose target is a sensitive path (`.git/…`, `.github/workflows/…`,
  `.env*`, key/credential files, `.vein/…`, etc. —
  `vein.core.is_sensitive_path`, plus the resolved symlink target
  where detectable) show an in-card warning, and the first Apply
  click only arms the confirmation; a second click is required to
  actually write. Classification is best-effort by path name
  (`is_sensitive_path`): known credential/CI/automation names
  flag, but a secret under an innocent name (e.g.
  `vault/data.json`) is not detected, and some innocent names
  (`docs/setup/action.yml`, `notes.age.md`) still confirm — an
  extra confirm is accepted over a missed secret. The same
  applies to *sending* a sensitive open
  file as agent context: the first Send only arms a confirm for
  the exact (path, ask, buffer text, selection), a second Send on
  that exact context proceeds, empty input never arms, and tab
  switch/close, file or ask edits, and panel Clear all disarm.
- **Git never runs on workspace open.** Opening a folder (startup
  or workspace switch) runs no git at all; the GIT panel / Refresh
  / diff / palette "Git status" is an explicit per-workspace trust
  opt-in, reset on every workspace switch. That explicit run is
  additionally hardened so a hostile repo does not turn it into
  code execution: `-c core.fsmonitor=` (no repo-configured
  fsmonitor program), `--attr-source=<empty tree>` on git ≥ 2.40
  (attributes are read from a tree with no .gitattributes, so
  in-tree attributes cannot select clean/smudge/process filter
  drivers — status hashes worktree files through the clean
  filter — diff drivers, or textconv programs; there is no
  wildcard `-c filter.*.clean=` override), `-c
  core.attributesFile=` (no global/system attributes file),
  `-c core.pager=cat -c diff.external=`, `--no-ext-diff
  --no-textconv --ignore-submodules=all --no-optional-locks`.
  Trade-off: files normally normalized by a filter (e.g. Git LFS
  pointers) can show as modified and diffs are raw bytes.
  Residuals, stated plainly: `$GIT_DIR/info/attributes` is still
  consulted (local-only state, never cloned, no flag overrides
  it), and git < 2.40 has no `--attr-source` so in-tree
  attributes are read as usual there — the trust opt-in is the
  control for both: only open the GIT panel in a workspace you
  trust.
- **Vein's own file writes** are confined to the opened workspace
  (normalized path must stay under the workspace root; `..`, absolute
  escapes and symlink escapes are rejected where detectable) — with
  one stated exception: this is check-then-act, so a concurrent local
  process swapping a parent directory for a symlink between the check
  and the write can redirect the write outside the workspace (see
  TOCTOU residual below; confinement does **not** hold under that
  attack). This guard covers Vein's read/write/list operations only.
- **Commands are not confined and there is no sandbox.** Run-panel and
  approved agent commands execute via the shell (`sh -c` / `cmd /C`)
  with cwd = workspace root, but with the user's full privileges: they
  can read/write anywhere the user can. The explicit approval (or the
  user typing it themselves) is the only control — read commands before
  approving them.
- API keys live only in env/local config outside the repo; never in the
  repo, site, logs, or videos, and never in argv. In transit to curl the
  key briefly sits in an OS temp config file created exclusively
  (`CreateNew`/`O_EXCL`) with mode `0600` and deleted after the call
  (Windows: temp-dir ACLs instead of mode bits — see Agent design for
  the residual risk). HTTPS is enforced (plain HTTP only for
  `127.0.0.1`/`localhost` with an exact host boundary, userinfo
  rejected), newlines/control characters are rejected in key/URL/model,
  and curl runs with `-q`, a `--proto` allowlist, and `--` before the
  URL.
- Run panel executes exactly what the user typed, starting in the
  workspace directory (cwd only — see above), showing
  stdout/stderr/exit code. It is a command runner, not a full PTY
  terminal yet (`ui.terminal` exists upstream; evaluate next).
- **Child processes get an allowlisted environment, never Vein's.**
  Every child Vein spawns — run-panel and approved agent commands,
  git, and the agent curl — receives an exact replacement
  environment (`std.sys.Command.env`): PATH/HOME/locale/temp basics
  plus Windows startup basics, and nothing else
  (`child_env_allowed` in `app/host.blood`). `VEIN_AGENT_*` and
  every other secret-bearing variable, inherited `GIT_*`
  (`GIT_DIR`, `GIT_CONFIG_*`), proxy variables (which could
  redirect the agent curl), and loader hooks (`LD_PRELOAD`,
  `DYLD_*`) do not cross. Git children additionally get Vein's own
  pins (`GIT_TERMINAL_PROMPT=0`, `GIT_PAGER=cat`). A run-panel
  command that needs a variable sets it in the command itself
  (`FOO=bar make`) — the user's explicit choice, visible in the
  command they approved/typed. Trade-off: `SSH_AUTH_SOCK` and
  proxy variables (`http_proxy`/`https_proxy` and friends) are
  scrubbed with everything else not allowlisted, so ssh-based
  git (agent-held keys) and proxied tools in the run panel do
  not work from inherited settings — they need the variable set
  inline in the command (`SSH_AUTH_SOCK=... git push`), as do
  tools that relied on other inherited toolchain variables.
- **Save refuses to silently overwrite an external change.** Each
  tab remembers the exact disk text it was opened from / last
  saved as (raw, so CRLF files do not false-positive). At save
  time the file is re-read; if it changed, was deleted, or became
  unreadable (binary / over 2 MiB) since, the first Save only
  warns and arms, and a second Save overwrites that exact
  on-disk state — if disk changed again after the warning, Save
  warns afresh instead of overwriting the newer state unseen.
  The check is at save time only; there is no file watcher yet,
  so an external change is not flagged until you save. Saving
  preserves the file's newline style and, for an existing file,
  its mode bits; a newly created file gets mode `0600` masked by
  umask on POSIX (so a new script is not executable until the
  user chmods it).
- **Agent history is bounded and context-free.** Multi-turn
  context keeps at most 12 turns / 48 KiB (16 KiB per turn,
  oldest dropped) of prior asks and reply prose — never prior
  file context, never proposed file text, and never an exchange
  whose context file was sensitive (its prose may quote the file
  the user confirmed for that one ask). Panel Clear and
  workspace switch drop history with the transcript.

## Known limits (honest list)

- **Find-in-files UI wired**: Ctrl/Cmd+Shift+F panel over
  `core/search.blood`; bounded walk (2000 files / 32 MiB read budget,
  truncation reported), dirty buffers searched instead of disk,
  case/whole-word toggles, click a hit to open + select it. Results
  are from the last explicit search, not live-updated.
- **No editor clipboard.** Copy/paste works in text fields; the editor
  surface has none. Upstream evidence (0.0.23): `ui.Effect`
  (`pkg/ui/app.blood`) has no clipboard variant, `ui.run` /
  `Window.run_with` callbacks receive no `Window`, and the only API
  is `Window.clipboard_read/write` (`pkg/ui/window/core.blood`),
  which needs that handle. Owning the event loop
  (`Window.open` + `poll_inputs_with` + `Scene.step_host_with`)
  could reach it, but replaces the tested `ui.run` loop with a
  hand-rolled one that cannot be exercised headless — not landed
  blind.
- **Dirty-quit guard, partial.** Closing a dirty tab asks, and
  Ctrl/Cmd+Q / palette Quit now ask too (save-all & quit, discard,
  keep editing; a failed save-all stays open). The window close
  button still does not warn: `ui.run` / `Window.run_with` have no
  close-request/on-quit hook and `EV_QUIT` ends the loop with state
  moved in, so unsaved work can still be lost that way.
- **Synchronous agent and run panel, with deadlines.** The agent call
  blocks the UI until the reply lands or the 120s curl timeout
  fires; run-panel / approved commands block but are killed at a
  60s deadline (`std.sys.Command.timeout_ns`; exit code -2 in the
  panel, output before the kill is discarded by the runtime), git
  calls at 30s. No streaming and no mid-run cancel button: async
  execution needs a result channel back into shell state that
  `ui.run` does not provide (no inbox; linear thread/child handles
  do not fit the by-value `State` draw/update shape).

### Security residuals (known, accepted for 0.3.0-dev only)

The following are real gaps found in QA, stated plainly rather than
papered over. They are acceptable for the current **0.3.0-dev**
development prerelease, and **blocking for any production
release or security claim**: Vein must not be presented as
production-ready or security-hardened until each is fixed or explicitly re-scoped with
the claim narrowed to match.

- **Unicode/case aliasing.** Existence and open-tab matching fold
  ASCII case only. On macOS/Windows, Unicode NFC/NFD variants and
  non-ASCII case variants of a path can alias the same on-disk file
  without matching Vein's checks, and NTFS 8.3 short names
  (`LONGFI~1.TXT`) can alias a target the long-form checks never saw.
  A proposal could therefore target a file whose existence/sensitive
  status was assessed under a different spelling.
- **Hardlinks.** A hardlink inside the workspace to a sensitive file
  is indistinguishable by path: path-based sensitive checks see the
  innocent link name, not the sensitive inode it shares, so the
  sensitive-path confirm gate can be bypassed, and the captured
  base/diff is read through the link. The write consequence is
  narrower than "the sensitive file gets overwritten": Vein's only
  workspace-file write path is `write_file` →
  `std.sys.Fs.write` (save-atomic), which
  creates a sibling temp file, fsyncs, and renames it over the
  target name, preserving the existing file's mode bits. On POSIX
  that rename replaces the workspace directory entry with a new
  inode — it does not write through the hardlink, so the sensitive
  inode and its other link(s) keep their old content; the workspace
  name is silently unlinked from it and replaced. On Windows Vein
  relies on the same documented save-atomic rename-over contract (including
  replacing a symlink without following it), but hardlink
  replacement semantics there have not been separately verified, so
  no Windows-specific hardlink consequence is claimed here.
- **TOCTOU symlink swap.** The confinement checks are check-then-act
  with no descriptor-relative open, so a concurrent local process
  that swaps a *parent directory* component for a symlink between
  the last check and the write can redirect the write —
  including outside the workspace: confinement does **not** hold
  under that attack, and the checked identity of the target is not
  guaranteed at write time. Only the final component is
  rename-protected: the save-atomic write (`std.sys.Fs.write`,
  via `write_file`) renames its sibling temp file
  over the final name, so a final-component symlink swapped in at
  the last moment is replaced rather than followed (but if a parent
  component was swapped, that rename happens in the attacker's
  directory). Closing this needs descriptor-relative child opens
  the Blood 0.0.23 Fs API does not expose for mutation.
- **`list_dir` errors read as empty in the existence check.** The
  tree UI distinguishes "could not read that folder" from empty
  (`list_dir_result`, root and subdirectories), but the proposal
  existence search still treats a failed listing as no entries, so
  in a write-only (or otherwise unlistable) directory an existing
  file can look missing to that check.
- **Chunked agent responses.** curl `--max-filesize` (4 MiB) bounds
  responses with a known `Content-Length`; a chunked response from a
  hostile endpoint declares no length, so it can buffer in memory
  until the 120s timeout, and is only refused by the post-capture
  length check. The endpoint is user-configured (BYOK), which bounds
  who can exploit this, but the bound is the timeout, not 4 MiB.

## Branding

Single source: `core/branding.blood` (`name()`, `brand()`, `tagline()`,
`version()`). Rename = edit that file + package names. Directory:
`~/workspace/vein-code`.
Version: `version()` reports **`0.3.0-dev`** for the development
prerelease (no production release yet)
(so `--version` prints `vein.code 0.3.0-dev — …`); the package
manifests (`core/package.blood`, `app/package.blood`) carry `0.3.0`;
whether Blood's manifest version parser accepts a `-dev` prerelease
suffix is unverified, so the `-dev` suffix lives only in `version()`.
Repo: https://github.com/californiaAlmonds/vein-code (public, MIT;
branch protection on `main` — code lands via feature branch + PR).
