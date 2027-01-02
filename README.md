<div align="center">

<img src="assets/banner.svg" alt="vein.code — the lightweight agentic IDE being built in Blood. Code flows, agents assist, you approve." width="880">

[![Blood 0.0.23](https://img.shields.io/badge/Blood-0.0.23-8b0000?style=flat-square&labelColor=1a0505)](https://github.com/anomalyco/blood)
[![Status: 0.3.0-dev prerelease](https://img.shields.io/badge/status-0.3.0--dev%20prerelease-b91c1c?style=flat-square&labelColor=1a0505)](#status)
[![License: MIT](https://img.shields.io/badge/license-MIT-8b0000?style=flat-square&labelColor=1a0505)](LICENSE)
[![Downloads](https://img.shields.io/github/downloads/californiaAlmonds/vein-code/total?style=flat-square&labelColor=1a0505&color=b91c1c)](https://github.com/californiaAlmonds/vein-code/releases)
[![Stars](https://img.shields.io/github/stars/californiaAlmonds/vein-code?style=flat-square&labelColor=1a0505&color=b91c1c)](https://github.com/californiaAlmonds/vein-code/stargazers)

[Prerelease builds](https://github.com/californiaAlmonds/vein-code/releases/tag/v0.3.0-dev) ·
[Website](https://californiaalmonds.github.io/vein-code/) ·
[Architecture](docs/architecture.md) ·
[Ship or Slop](https://www.youtube.com/@ShipOrSlopAI)

</div>

## What is Vein?

Vein is a lightweight code editor with an agentic AI panel, in the spirit of
Zed and VS Code — but written in
[Blood](https://github.com/anomalyco/blood), the pre-alpha systems language by
Anomaly, rendering as a native GPU window. No Electron. No web wrapper.

The agent works *with* you, not instead of you: it sees the file you're
editing, proposes changes as a diff, and **nothing is written or run until
you approve it**. Your code, your keys, your call.

> [!WARNING]
> **Vein is early.** The current build reports `0.3.0-dev` — a development
> prerelease with unsigned binaries on GitHub — and Blood itself is pre-alpha (0.0.23, no backward
> compatibility promised before 1.0). Expect sharp edges. Do not use Vein —
> or Blood's unaudited crypto/TLS — in production yet.

## Status

**`0.3.0-dev` — development prerelease, building in public. Unsigned
builds for Linux, macOS, and Windows are on the [GitHub release page](https://github.com/californiaAlmonds/vein-code/releases/tag/v0.3.0-dev);
this is not a production release.** The code is on `main`
(branch-protected; changes land via pull request) and builds from source
with the Blood toolchain (below). 370 tests pass in this tree
(223 core + 147 app, headless; unreleased — the downloadable
v0.3.0-dev binaries are the earlier 317-test build), and CI is green
on `main` on Linux, macOS and Windows — the Windows job
is continue-on-error while upstream Blood `ui` is experimental there, so
Windows is proven less strongly than Linux/macOS. The native window has
been rendered and screenshot-verified on Linux (software Vulkan under
Xvfb/lavapipe — see Screenshots). Documented security residuals in
[STATUS.md](STATUS.md) still block any production claim.

| Piece | State |
| --- | --- |
| Core logic: buffer, file tree, search, diff/patch, path guard, bracket matching, go-to-line, duplicate/move/delete lines, indent/outdent lines, toggle line comment, toggle block comment, word motion/deletion, delete to start/end of line, transpose characters, insert line above/below, join lines, sort lines, reverse lines, remove empty lines, convert indentation, select line(s), expand/shrink selection, jump to matching bracket, transform case, auto-closing brackets/quotes, settings file parse/render | Done; 223 core tests |
| Native shell: tabs, editor surface, command palette, find | Done in dev build; GUI screenshot-verified on Linux |
| Agent layer (BYOK, diff apply/reject, command approval) | Done in dev build; synchronous, no streaming yet |
| Run panel + git panel | Done in dev build; run commands killed at a 60s deadline |
| Find in files (Ctrl/Cmd+Shift+F), dirty-quit guard | Done in dev build |
| CI: Linux / macOS / Windows | Green on all three (Windows experimental upstream, continue-on-error) |
| Editor clipboard, async agent/run | Blocked on upstream Blood `ui` surface |
| Latest prerelease | 0.3.0-dev on GitHub (unsigned); production release after security residuals close or are re-scoped |

Built in public on [Ship or Slop](https://www.youtube.com/@ShipOrSlopAI).

## Screenshots

Real captures of the earlier `0.1.0-dev` window on Linux, rendered with software
Vulkan (lavapipe) under Xvfb — not a mockup, and not a GPU desktop. The
workspace shown is a throwaway test folder.

![Vein welcome screen: file tree, quick-open and command-palette shortcuts, and the approval-first agent note](assets/screenshot-welcome.png)

![Vein editor with syntax highlighting and the find bar showing two matches](assets/screenshot-editor-find.png)

![Vein editor with the agent panel open: "proposes, you approve"](assets/screenshot-agent.png)

## What works today (0.3.0-dev)

Alt/Option+Up/Down move, Shift+Alt/Option+Up/Down copy, join
lines (Ctrl/Cmd+Shift+J), sort lines and reverse lines
(command palette),
convert indentation to spaces/tabs (command palette),
select line(s) (command palette), jump to matching bracket
(`Ctrl/Cmd+Shift+\`, also in the command palette), transform
to uppercase/lowercase/title case (command palette), editor
font zoom (Ctrl/Cmd+= / - / 0, also in the command palette)
with the size persisted across restarts in a settings file,
the light/dark theme toggle, the line-numbers toggle and
auto-closing brackets/quotes (Toggle theme / Toggle line
numbers / Toggle auto-closing brackets in the command
palette, all persisted in the same settings file),
bulk tab close (Close other tabs / Close saved tabs in the
command palette; unsaved tabs are never closed silently),
reopen closed tab (Ctrl/Cmd+Shift+T, also in the command
palette; a discarded unsaved tab reopens with its unsaved
text, in-memory only, last 10 closed tabs),
the scrolling palette/quick-open window, and run-panel
command-history recall below
are in the downloadable v0.3.0-dev binaries (new since v0.2.0-dev).
Move tab left/right (Ctrl/Cmd+Shift+PageUp/PageDown, also
Move tab left / Move tab right in the command palette; the
active tab swaps with its neighbour and stays active),
Close all tabs (command palette; unsaved tabs are never
closed silently, so they stay open and the status line
reports how many were kept), Save all files (command
palette only — no keyboard chord; dirty tabs are saved in
tab order past failures, clean tabs are not rewritten, and
the status line reports how many were saved and how many
were not), Expand selection (command palette only;
word, then line(s) content, then whole buffer, one stage
per invoke), Shrink selection (command palette only;
walks the expand stages back to the original caret, and
refuses unless the buffer is in exactly the state the expand left),
Remove empty lines (command palette only; empty and
whitespace-only lines in the selection, or the whole buffer
when nothing or a single line is selected), Toggle block
comment (command palette only; wraps/unwraps the selection
or the caret line in the file type's block-comment tokens,
refusing when the target already contains the closing
token — or `--` inside an HTML/XML comment, which XML
forbids — a clean no-op where a type has no block
comment), Delete to start of line / Delete to end of
line (command palette only; from the caret to the line
edge without touching the newline, a selection deleting
exactly as delete word does, a BOM never deleted, the
status line reporting the character count, and a caret
already at the edge a clean no-op), Transpose characters
(command palette only; swaps the characters around the
caret, dragging one right on repeat, last two at the line
end, a selection or line start a clean no-op, a BOM never
moved), and the star banner /
feedback / manual update check / in-app notifications
below are unreleased for the
next prerelease; they are not in the downloadable
v0.3.0-dev binaries (the 317-test build).

- **Editor** — open a workspace folder, file tree, tabs, multiline editing,
  dirty indicators, save, find/replace in file, find in files
  (Ctrl/Cmd+Shift+F), go to line (Ctrl/Cmd+G, `N` or `N:col`), bracket-pair
  highlighting, jump to matching bracket (`Ctrl/Cmd+Shift+\`,
  also in the command palette; with the caret on or immediately
  after a bracket it lands on the matching bracket character —
  the same pair highlighting shows, string/comment brackets
  inert — repeating toggles between the ends, the selection
  collapses to the target, and no matching bracket is a clean
  no-op; navigation only, never an edit), toggle line comment (Ctrl/Cmd+/, also in the command
  palette; token by file type, shebang line never touched, clean no-op
  where a file type has no line comment), toggle block comment
  (command palette only, no keyboard chord, unreleased; the
  selection, or the caret line when nothing is selected,
  wrapped/unwrapped in the file type's block-comment tokens
  — `/* */`, `<!-- -->`, `{- -}`, `(* *)`, Lua `--[[ ]]`
  (levelled Lua forms like `--[==[ ]==]` are not recognised;
  wrapping one in a plain long comment is safe) — with the
  selection kept on the same text, a target already
  containing the closing token refused with nothing
  changed, as is a wrap that would put `--` inside an
  HTML/XML comment (ill-formed XML; refused uniformly for
  HTML/Markdown too rather than guessing the flavour,
  while unwrapping an existing `--`-containing comment
  stays allowed), a blank caret line and file types
  with no block comment clean no-ops, a BOM pinned at
  byte 0), duplicate line(s)
  (Ctrl/Cmd+Shift+D, or Shift+Alt/Option+Up/Down to copy
  line(s) up/down), move line(s) (Alt/Option+Up/Down, or
  Ctrl/Cmd+Shift+Up/Down), delete
  line(s) (Ctrl/Cmd+Shift+K), indent/outdent line(s)
  (Ctrl/Cmd+] / Ctrl/Cmd+[, Tab with a selection indents and
  Shift+Tab outdents, Tab alone inserts spaces; four-space unit,
  blank lines skipped), word motion (Ctrl on Linux/Windows or Alt/Option anywhere
  +Left/Right, Shift selects; Cmd+Left/Right keep line start/end) and
  delete word (same modifiers +Backspace/Delete, also in the command
  palette; staged whitespace/word/punctuation runs, BOM never
  deleted), delete to start/end of line (command palette
  only, no keyboard chord, unreleased; from the caret to
  the caret line's edge, never crossing or deleting the
  newline, a non-empty selection deleting exactly the
  selection like delete word, a BOM at byte 0 never
  deleted or displaced, the status line reporting how
  many characters went, a caret already at the edge a
  clean no-op, and a change one undo step), transpose
  characters (command palette only, no keyboard chord,
  unreleased; swaps the characters around the caret, a
  repeat dragging one right, the last two at the line
  end, a selection or the line start a clean no-op, a
  BOM never moved, one undo step), insert line
  below/above (Ctrl/Cmd+Enter /
  Ctrl/Cmd+Shift+Enter, also in the command palette; the new
  line inherits the caret line's indentation, a BOM is never
  displaced), join lines (Ctrl/Cmd+Shift+J, also in the command
  palette; the selected lines, or the caret line with the next,
  collapse into one with edge whitespace trimmed and blank lines
  dropped, caret at the join boundary, a BOM stays at byte 0,
  plain Ctrl/Cmd+J still toggles the run/git panel), sort lines
  ascending/descending (command palette only, no keyboard chord;
  the selected lines, or the whole buffer when nothing or a
  single line is selected, in plain case-sensitive lexicographic
  order with indentation in the key, blank lines first ascending,
  the trailing newline never moved, a BOM pinned at byte 0,
  already-sorted is a clean no-op), reverse lines (command
  palette only, no keyboard chord; the selected lines, or the
  whole buffer when nothing or a single line is selected, in
  reverse order, the trailing newline never moved, a BOM
  pinned at byte 0, a palindromic block is a clean no-op),
  remove empty lines (command palette only, no keyboard
  chord, unreleased; the selected lines, or the whole buffer
  when nothing or a single line is selected, with empty and
  whitespace-only lines removed, the trailing newline
  preserved, a BOM pinned at byte 0, the status line
  reporting how many lines were removed, and nothing to
  remove a clean no-op),
  convert indentation
  to spaces/tabs (command palette only, no keyboard chord;
  the whole buffer, and only each line's leading whitespace
  converts — to spaces, each tab expands to the next
  multiple-of-4 column counting what precedes it; to tabs,
  every group of four consecutive spaces becomes one tab,
  leftover spaces and existing tabs stay and an existing
  tab resets the space count — blank/all-whitespace lines
  are skipped entirely, interior/trailing whitespace is
  untouched, a BOM stays pinned at byte 0 with the
  indentation after it still converting, caret/selection
  rows are unchanged with columns mapped through the
  conversion, unchanged indentation is a clean no-op, and
  a change is one undo step), select line(s)
  (command palette only — Ctrl/Cmd+L toggles the agent
  panel; selects the caret line or widens the selection to
  whole lines, repeating expands one line downward, a BOM
  is never included, and selecting is not an edit), transform
  to uppercase/lowercase/title case (command palette only, no
  keyboard chord; a selection transforms exactly as selected,
  and with no selection the word at the caret transforms
  instead — an apostrophe inside a word joins it, so `don't`
  is one word, and no word at the caret is a clean no-op.
  Only ASCII letters are case-mapped: non-ASCII characters
  pass through unchanged, so `café` uppercases to `CAFé`
  (non-ASCII punctuation counts as a word character too,
  so curly quotes do not start a title word).
  Title case capitalizes each word's first letter and
  lowercases the rest — a non-ASCII character counts as
  that first letter but is itself unchanged, so `ÉLAN`
  titles to `Élan` (`don't` -> `Don't`, `hello_world` ->
  `Hello_world`, `123abc` -> `123Abc`); a BOM at byte 0 is
  never included, already-in-case is a clean no-op,
  caret/selection are preserved, and a change is one undo
  step), editor font zoom (Ctrl/Cmd+= zooms in, Ctrl/Cmd+-
  out, Ctrl/Cmd+0 resets, also Zoom In/Out/Reset in the
  command palette; 9-24pt around the 13pt default, editor
  surface only — chrome and panels keep their sizes — with
  line height, click mapping, wheel scrolling and the
  visible-line count following the size; the size persists
  across restarts in a plain settings file —
  `$XDG_CONFIG_HOME/vein/settings`, `~/.config/vein/settings`,
  or `%APPDATA%\vein\settings` on Windows, first readable
  wins, same candidate order on every OS — under the
  `editor_font_pt` key, separate from the agent config
  file that holds the API key; saving merges
  into the file so unknown keys and comments survive, and a
  symlinked settings file or `vein` directory is refused
  rather than followed), a light/dark theme toggle (Toggle
  theme in the command palette; dark is the default, the
  choice persists as `theme = light|dark` in the same
  settings file, and saving any key preserves the others),
  a line-numbers toggle (Toggle line numbers in the
  command palette; on by default, off collapses the gutter
  to a small left padding with click mapping following, and
  the choice persists as `line_numbers = on|off` in the
  same settings file), auto-closing brackets and quotes
  (typing `(` `[` `{` or a quote inserts the pair with the
  caret between the halves, typing the closer/quote again
  overtypes it, typing an opener/quote with a selection
  wraps the selection and keeps it selected, and Backspace
  between a pair deletes both halves; a quote pairs only
  between non-word neighbours (a non-ASCII neighbour
  counts as a word neighbour), so `don't` keeps its
  apostrophe, and quotes do not pair in prose files
  (.txt/.text/.log) while brackets pair everywhere; angle
  brackets do not pair, there is no Enter-expansion between
  `{}` yet, and pairing has no string/comment awareness.
  Toggle auto-closing brackets in the command palette turns
  it off, persisted as `auto_close = on|off` in the same
  settings file, on by default), syntax
  highlighting, quick file switch, and a
  dirty-quit guard on Ctrl/Cmd+Q / palette Quit (save-all / discard / keep
  editing; the window close button cannot be vetoed yet — no upstream
  close-request hook).
- **Command palette** — keyboard-first actions, like you'd expect.
  Quick-open and the palette show a 14-row window that follows the
  selection through longer result lists (all 61 commands are
  listed on an empty query, toggle-block-comment, delete-to-start/end-of-line, transpose-characters, reverse-lines, remove-empty-lines,
  convert-indentation, transform,
  zoom, theme, line-numbers, auto-closing, bulk tab-close,
  reopen-closed-tab, move-tab, save-all-files and expand/shrink-selection commands included). The bulk tab-close commands
  (Close other tabs / Close saved tabs / Close all tabs,
  the last unreleased) never
  close an unsaved tab silently — unsaved tabs stay open
  and the status line says how many were kept. Reopen closed
  tab (Ctrl/Cmd+Shift+T) restores the most
  recently closed tab — unsaved text, caret/selection and
  scroll included — from an in-memory stack of the last 10
  closed tabs (never persisted, cleared on workspace
  switch); reopening a path that is already open switches
  to that tab instead of duplicating it. Move tab left/right
  (Ctrl/Cmd+Shift+PageUp/PageDown, unreleased) swaps the
  active tab with its neighbour — the same tab stays active,
  contents and dirty state untouched, clean no-op at either
  edge. Save all files (command palette only, unreleased)
  saves every dirty tab in tab order, continuing past a
  tab that refuses or fails; clean tabs are not rewritten.
  Expand selection (command palette only, unreleased)
  widens the selection one stage per invoke — word at the
  caret, line(s) content, whole buffer — and never
  dirties the buffer or records an undo step. Shrink
  selection (command palette only, unreleased) walks those
  stages back one per invoke to the original caret; it
  only undoes recorded expands, and refuses — clearing the
  recorded history — unless the buffer is back in exactly
  the state the expand left. Delete to start of line /
  Delete to end of line (command palette only,
  unreleased) delete from the caret to the caret line's
  edge — or the selection, like delete word (a BOM at
  byte 0 is never deleted) — reporting the character
  count in the status line. Transpose characters
  (command palette only, unreleased) swaps the characters
  around the caret — repeat to drag one right; at the line
  end the last two swap — with a selection, the line
  start, or a line under two characters a clean no-op.
  Up/Down step, PageUp/PageDown jump one window, and
  Home/End jump to the first/last result (in the palette they
  navigate the list rather than moving the query caret, as in
  VS Code; position shown in the hint line).
- **Agent panel** — bring your own key (any OpenAI-compatible endpoint).
  Chat with the current file/selection as context; proposed edits arrive as a
  diff you apply or reject. Agent-proposed commands are shown verbatim and run
  only on explicit approval (see the security model — approval is not a
  sandbox). Synchronous: the UI freezes during a call (120s timeout), no
  streaming yet.
- **Run panel** — run a command in the workspace, see stdout/stderr/exit code;
  commands are killed after a 60s deadline (synchronous, no mid-run cancel yet).
  Plain Up/Down in the command field recalls earlier run-panel commands
  (in-memory only, this session/workspace, capped at 100, consecutive
  duplicates suppressed; agent-approved commands are not recorded, and
  Clear or switching workspace drops the history).
- **Git panel** — branch, changed files, diff view. Explicit per-workspace
  trust opt-in: git never runs just because you opened a folder.
- **Star, feedback, updates, notifications** (unreleased) — a
  first-open banner ("Enjoying Vein? Star it on GitHub", Star /
  Dismiss) that never shows again once dismissed or starred
  (`star_banner = dismissed` in the settings file, separate from
  the agent config); Star on GitHub, Send feedback and Report a
  bug in the command palette open the repo / a prefilled GitHub
  issue form in your browser (version and OS placeholders you can
  edit or delete — Vein sends nothing itself); Check for updates
  (palette only) makes one manual GET to the GitHub releases API
  and reports whether a newer release exists, with Open latest
  release to view it — **no startup check, no auto-download or
  install, no telemetry**; the only data sent is that plain GET
  with a `Vein/<version>` User-Agent, and GitHub sees your IP as
  with any web request. In-app notifications (a dismissible
  banner stack under the tab bar, no OS notification permission)
  report update availability and save/agent/run completion or
  failure; info entries auto-expire, errors stay until dismissed,
  and Toggle notifications in the palette turns them off
  (persisted as `notifications = on|off`; the status line always
  reports outcomes either way).

Known limits: no editor clipboard yet (text fields only — upstream `ui`
does not expose the clipboard to `ui.run` callbacks), no streaming or
mid-run cancel, and the window-close veto above. Full list in
[STATUS.md](STATUS.md).

### Why Vein owns its buffer

Blood's `ui` editor widget can't yet expose edited text back to the app
(verified in 0.0.23), and an IDE that can't read its own buffer can't save
files. So Vein owns its buffer and renders visible lines itself —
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

CI builds and tests Vein on all three platforms below. Only what CI
actually proves is claimed per platform — nothing more.

| Platform | Notes |
| --- | --- |
| **Linux** x86-64 | Native window needs Clang ≥ 19, Vulkan, `wgpu-native` v29, Wayland/XCB dev packages |
| **macOS** Apple Silicon | Xcode Command Line Tools ≥ 16.3 |
| **Windows** | Experimental upstream in Blood (Win32 / Direct3D 12 / DirectWrite) |

Prerelease builds are unsigned/unnotarized; there is no signed release build yet.

## Build from source

You need the [Blood 0.0.23 toolchain](https://github.com/anomalyco/blood)
installed, plus the platform dependencies above. Then:

```sh
git clone https://github.com/californiaAlmonds/vein-code.git
cd vein-code

blood check
blood test core/
blood test app/
blood build vein.main --release -o dist/vein   # dist/vein.exe on Windows
./dist/vein [WORKSPACE_FOLDER]
```

On Linux, commands that compile the `ui` host C need Vein's compiler wrapper
(`BLOOD_CC=scripts/blood-cc`, plus a wgpu-aware clang shim) — follow
[CONTRIBUTING.md](CONTRIBUTING.md) for the exact Linux setup and why the
wrapper exists. Without the renderer pieces, headless tests still run;
opening a native window does not.

## Agent setup (BYOK)

The approval flow:

1. **You prompt** — current file and selection go as context.
2. **The agent replies** — chat and/or a proposed edit.
3. **You review the diff** — apply or reject it.
4. **Only then, disk** — rejecting writes nothing. Proposed commands are
   shown verbatim and run only on approval.

Vein never ships with anyone's API key. Configure your own endpoint:

```sh
export VEIN_AGENT_BASE_URL="https://api.openai.com/v1"   # any OpenAI-compatible API
export VEIN_AGENT_MODEL="your-model"
export VEIN_AGENT_API_KEY="…"                            # yours, stays on your machine
```

Keys live only in your environment or local config outside this repo — never
in the repo or the site.

## Security model

- The agent **never silently writes files or runs commands**.
  Every mutation is a diff you apply; every command is shown verbatim for your
  explicit approval.
- **Approved commands are not sandboxed.** They start
  in the workspace directory but run with your user privileges and can reach
  anything your account can. Read every command before approving it —
  approval is the only gate.
- Vein's own file writes are confined to the opened workspace;
  path-traversal and symlink escapes are rejected where detectable
  (residuals, including a check-then-act symlink-swap gap, are listed in
  [STATUS.md](STATUS.md)).
- Agent transport uses the system `curl` (Blood's TLS is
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

- **Now (`0.3.0-dev`)** — editor, palette, agent diffs, run + git panels,
  find in files, dirty-quit guard, 3-OS CI. Development prerelease on GitHub.
  Move tab left/right, Close all tabs, Save all files, Expand/Shrink selection,
  Remove empty lines, Toggle block comment, Delete to
  start/end of line, Transpose characters, the star banner, feedback/bug links,
  the manual update check and in-app notifications are
  unreleased for the next prerelease (370 tests in this tree;
  downloadable binaries are the 317-test build).
- **Next** — close or re-scope the security residuals; editor clipboard and
  async agent/run with cancellation (both wait on upstream Blood `ui`);
  streaming agent replies.
- **Later** — LSP support, real terminal, custom themes/settings UI
  (light/dark, line-numbers and auto-closing toggles landed,
  in v0.3.0-dev), extensions, debugger, multi-root workspaces, signed/notarized releases.

## Independent project

Vein (vein.code) is an independent IDE project. It is not affiliated with
Anomaly (Blood's authors) or with other projects named "Vein" in the Blood
ecosystem. Built in public; feedback and issues welcome.

## License

[MIT](LICENSE) © Deepak Kumar

<div align="center">

**vein.code** — *code flows through it*

</div>
