# Vein roadmap

**Vein — the lightweight agentic IDE written in Blood** (brand: vein.code).
Independent project, not affiliated with Anomaly or other projects named
"Vein". Blood is pre-alpha (0.0.23); Vein is **in development** —
a v0.3.0-dev development prerelease with unsigned binaries is
published, but there is no production release yet (builds report
version `0.3.0-dev`). This roadmap is intent, not a promise — upstream Blood
capabilities decide several items below. Architecture facts:
[architecture.md](architecture.md).

## v0.1 — first usable editor + approval-first agent

Scope (matches architecture.md):

- **Own buffer, own rendering.** `vein.core.Buffer` rendered by the app
  shell (visible lines, mono font, per-span syntax colours, caret /
  selection as styled segments). Line-based, no soft wrap, no IME
  composition display. Reason: Blood 0.0.23's `ui` editor widget cannot
  expose edited text to the app (`SharedDocument.doc` is private, no
  public accessor), so an IDE built on it could not save files.
- **Workspace basics:** open a folder, file tree, tabs, open/edit/save
  with dirty state, find in file, fuzzy file open (command palette).
  Find-in-files landed over `core/search.blood`
  (Ctrl/Cmd+Shift+F).
- **Syntax highlighting:** line-local lexer spans (generic + common
  languages by extension). Block comments/strings across lines are a
  known v0.1 limit.
- **Agent panel (BYOK, approval-first):** OpenAI-compatible endpoint
  from env/local config outside the repo; current file (+ selection) as
  context; replies may propose an edit (rendered as a diff preview,
  written only on Apply) or a command (shown verbatim, run only on
  Approve — approval is the control, not confinement: commands start
  with cwd = workspace root but run via the shell with the user's full
  privileges and can reach the whole filesystem; there is no sandbox.
  Vein's own file writes, by contrast, are path-guarded to the
  workspace). Transport: system `curl`; HTTPS is enforced (plain HTTP
  only for `127.0.0.1`/`localhost` with an exact host boundary, userinfo
  rejected; newlines/control characters rejected in key/URL/model;
  curl `-q`, `--proto` allowlist, `--` before the URL). Body +
  `Authorization` curl config go through OS temp files created
  exclusively (`CreateNew`/`O_EXCL`) with mode `0600`, deleted after the
  call (Blood 0.0.23 `Command` has no stdin, so no `-K -`); key never in
  argv/logs. Residual risk is the temp file's brief existence on disk
  (owner-only `0600` on POSIX; temp-dir ACLs on Windows). Synchronous request/response with a busy indicator — the
  UI freezes until the reply or the 120s timeout; **no streaming in
  v0.1**.
- **Run panel:** executes exactly what the user typed, starting in the
  workspace directory (cwd only, not confined — see above), showing
  stdout/stderr/exit code. Synchronous; v0.2 adds a 60s deadline
  (git 30s) so a hanging command is killed. A command runner, not a
  PTY terminal. (Command-history recall landed on `main`,
  plain Up/Down in the command field walks earlier
  run-panel commands, in-memory only, capped at 100, consecutive
  duplicates suppressed, in-progress draft restored past the
  newest; agent-approved commands are not recorded, and Clear or
  a workspace switch drops the history. It is in the
  downloadable v0.3.0-dev binaries (the 317-test build);
  the test count in this tree is now 370, unreleased.)
- **Known limits:** find-in-files UI and dirty-quit guard landed;
  still no editor clipboard (text fields only), synchronous
  agent/run (above).
  See architecture.md.
- **Git panel:** status/diff basics via the system `git` (read-mostly;
  mutations stay explicit user actions).
- **Platforms:** Linux + macOS (Apple Silicon) as the supported targets;
  Windows builds in CI as experimental (upstream `ui` is experimental:
  Win32/D3D12/DirectWrite). Binaries are unsigned/unnotarized.
- **CI:** GitHub Actions matrix (ubuntu / macos / windows) — `blood
  check`, headless `blood test core/`, app build, per-OS artifacts.
  Windows job continue-on-error until upstream drops "experimental".
- **Site:** static showcase on GitHub Pages
  (https://californiaalmonds.github.io/vein-code/). No custom domain
  yet — domain purchase skipped for now; canonical URL stays
  configurable (see [site-notes.md](site-notes.md)).

v0.1 is done when a person can open a real project, edit and save code
with highlighting, ask the agent for a change, review the diff, apply
it, and run a command — on Linux and macOS — with the security model in
architecture.md intact.

## v0.3+ — candidates, roughly in order

- **Wire up what v0.1 lacks:** find-in-files UI over the existing
  `core/search.blood` (landed), run-command
  deadline (landed: 60s kill; git 30s), dirty-quit guard for
  Ctrl/Cmd+Q + palette Quit (landed; window-close veto waits on an
  upstream close-request hook), editor clipboard (waits on upstream
  `ui` exposing clipboard to `ui.run` callbacks), and async
  agent/run execution with mid-run cancellation (so the UI stops
  freezing for up to 120s per agent call).
- **Streaming agent responses** via Blood `http` SSE / `ui.inbox` once
  the upstream http/tls stack is auditable enough to replace the curl
  transport (or alongside it). Token-by-token prose; edit proposals
  still land as diffs requiring Apply.
- **PTY terminal** via upstream `ui.terminal` (exists in 0.0.23;
  evaluate maturity), replacing/augmenting the run panel.
- **LSP client:** diagnostics, go-to-definition, hover, rename — starts
  with one server (e.g. Blood's own if/when usable) behind the same
  approval rules for workspace edits.
- **Landed (roadmap hardening):** informed-approval diff
  paging (Apply locked until full diff viewed) with bidi/control
  display escaping, nonce-delimited untrusted context, save
  newline-style + mode preservation, approval-gated read-only
  agent search tool, and render virtualization (visible editor
  window, sliced find matches, capped tree/transcript/diff).
- **Multi-root workspaces** and workspace trust prompts.
- **Themes + settings UI:** colour themes, font family, keybindings
  file. Settings stay plain files outside the repo. (Editor
  font zoom landed: Ctrl/Cmd+= / - / 0, 9-24pt,
  and the size now persists across restarts in the plain
  settings file — `editor_font_pt` in
  `$XDG_CONFIG_HOME/vein/settings`, `~/.config/vein/settings`,
  or `%APPDATA%\vein\settings`, separate from the agent
  config. Light/dark theme toggle landed:
  Toggle theme in the command palette, dark by default,
  persisted as `theme = light|dark` in the same settings
  file. Line-numbers toggle landed: Toggle
  line numbers in the command palette, on by default, off
  collapses the gutter to a small left padding with click
  mapping following, persisted as `line_numbers = on|off`
  in the same settings file. Auto-closing brackets/quotes
  landed: typing `(`/`[`/`{` or a quote pairs
  with the caret between the halves, a typed closer/quote
  overtypes, an opener/quote over a selection wraps it,
  Backspace between a pair deletes both halves; quotes
  pair only between non-word neighbours (a non-ASCII
  neighbour counts as a word neighbour; `don't` keeps
  its apostrophe) and not in prose files, angle brackets
  never pair, no Enter-expansion or string/comment
  awareness yet; Toggle auto-closing brackets in the
  command palette, on by default, persisted as
  `auto_close = on|off` in the same settings file; custom
  colour themes, font family, keybindings and a settings
  UI remain.)
- **Editor depth:** soft wrap, multi-cursor, minimap
  (only if it stays lightweight), IME composition display, revisit
  `v.editor` if upstream adds a `SharedDocument` text accessor.
  (Toggle line comment landed: Ctrl/Cmd+/ and the command
  palette toggle `//`/`#`/`--`/`;`/`%` by file type over the
  caret line or selection, tokens aligned at the minimum
  indent, blank lines and a shebang first line skipped, one
  undo step, caret/selection shifted with the edit, and a
  clean no-op where a file type has no line comment.
  Toggle block comment landed on `main`
  (unreleased): command-palette-only
  (no keyboard chord) wrap/unwrap of the selection, or
  the caret line when nothing is selected, in the file
  type's block-comment tokens (`/* */`, `<!-- -->`,
  `{- -}`, `(* *)`, Lua `--[[ ]]` — levelled
  `--[==[ ]==]` forms are not recognised or unwrapped,
  though wrapping one in a plain long comment is safe;
  Blood and Zig have no block comment and are clean
  no-ops, as is any type without one), markers recognised
  inside or immediately outside the target so toggling
  back restores the exact text and selection (except that
  a selection endpoint which included a BOM lands on the
  text after the BOM — the BOM is dropped from the
  selection by design, the text restored exactly), a
  target already containing the closing token refused
  with nothing changed, as is a wrap that would put `--`
  inside an HTML/XML comment (ill-formed XML; refused
  uniformly for HTML/Markdown too rather than guessing
  the flavour, while unwrapping an existing
  `--`-containing comment stays allowed), a blank
  caret line a clean no-op, a BOM pinned at byte 0, one
  undo step, refusing behind an overlay/bar/confirm like
  the other ops.
  Duplicate/move lines landed: Ctrl/Cmd+Shift+D copies the
  selected lines below with the selection landing on the copy;
  Ctrl/Cmd+Shift+Up/Down swaps the block with the neighbouring
  line; both one undo step, edge moves are clean no-ops, also
  in the command palette. Alt/Option+Up/Down move parity landed
  on the same move implementation and guard (refusing behind an
  overlay/bar/confirm), and Shift+Alt/Option+Up/Down copies
  line(s) up/down onto the duplicate implementation (caret/
  selection land on the lower block either way, as in VS Code).
  This Alt/Option move/copy parity is in the downloadable
  v0.3.0-dev binaries, this 317-test build. Ctrl/Cmd+Alt+Up/Down stays a no-op
  until multi-cursor exists.
  Delete line(s) landed: Ctrl/Cmd+Shift+K deletes the caret line or
  every line touched by the selection (a selection ending at
  column 0 excludes that final line), caret column clamped to
  the surviving line, selection cleared, one undo step, also
  in the command palette. Indent/outdent lines landed:
  Ctrl/Cmd+] / Ctrl/Cmd+[ indent or
  outdent the caret line or every line touched by the
  selection (column-0 end excluded) by the Tab key's
  four-space unit — outdent removes a leading tab or up to
  four spaces — blank lines and a BOM first line skipped both
  ways, shebang line treated like any other, caret/selection shifted with the
  edit, clean no-op when nothing can move, one undo step,
  also in the command palette. Tab parity landed: Tab with a
  selection indents those lines
  instead of replacing the selection with spaces, Shift+Tab
  outdents, and Tab alone still inserts the four-space unit;
  both share the indent/outdent implementation and status
  notes with Ctrl/Cmd+] / Ctrl/Cmd+[, refuse behind
  palette/help/confirm, work beside find/go-to-line/search
  bars like typing, and Cmd/Ctrl+Tab still cycles tabs. Word
  motion/deletion landed:
  Ctrl (Linux/Windows) or Alt/Option+Left/Right move by word
  (Shift extends, punctuation
  is its own stop, Cmd+Left/Right keep macOS line start/end —
  the modifiers are decoded per platform), the same modifiers +Backspace/
  Delete remove one staged whitespace/word/punctuation run
  (whitespace stops after one newline, a BOM is never
  deleted, one undo step, also in the command palette).
  Delete to start/end of line landed (merged,
  unreleased): command-palette-only
  (no keyboard chord is invented) deletion from the
  caret to the caret line's edge, never crossing or
  deleting the newline, a non-empty selection deleting
  exactly the selection like delete word, a BOM at byte
  0 never deleted or displaced (a caret before it
  deleting to the end removes what follows it and stays
  put), the character count reported in the status
  line, a caret already at the edge a clean no-op with
  redo preserved, one undo step, refusing behind an
  overlay/bar/confirm like the other ops.
  Transpose characters added on a feature branch
  (unreleased, not yet on `main`): command-palette-only
  swap of the characters around the caret, the caret
  landing after the pair so a repeat drags one character
  right, the last two swapping at the line end, whole
  multibyte characters, a selection, the line start, or
  a line under two characters a clean no-op with redo
  preserved, a BOM at byte 0 never moved, one undo step,
  refusing behind an overlay/bar/confirm like the other
  ops.
  Insert line below/above landed: Ctrl/Cmd+Enter / Ctrl/Cmd+Shift+Enter open a new
  line carrying the caret line's indentation with the caret
  at the end of it, selection cleared, one undo step, also
  in the command palette; a BOM is never displaced. Join lines
  landed: Ctrl/Cmd+Shift+J collapses the selected lines (a
  column-0 selection end excluded), or the caret line with the
  next, into one line — edge whitespace trimmed, blank lines
  dropped, caret at the first join boundary, selection cleared,
  one undo step, last line a clean no-op, also in the command
  palette; plain Ctrl/Cmd+J still toggles the run/git panel and
  Alt/Option combinations never join. Sort lines landed:
  command-palette-only ascending/descending (no keyboard chord,
  like VS Code) over the selected lines (a column-0 selection
  end excluded), or the whole buffer when nothing or a single
  line is selected — plain case-sensitive lexicographic order
  with indentation in the key, no locale or natural-number
  ordering, blank lines first ascending, stable in both
  directions, the trailing-newline final empty line never
  moved, a BOM pinned at byte 0, already-sorted a clean no-op,
  caret/selection keeping their rows with columns clamped, one
  undo step, refusing behind an overlay/bar/confirm like the
  other line ops. Reverse lines landed: command-palette-only
  (no keyboard chord) over the selected lines (a column-0
  selection end excluded), or the whole buffer when nothing
  or a single line is selected — trailing-newline final empty
  line never moved, BOM pinned at byte 0, palindromic block a
  clean no-op, caret/selection keeping their rows with
  columns clamped, one undo step, refusing behind an
  overlay/bar/confirm like the other line ops. Remove empty
  lines landed (merged, unreleased): command-palette-only (no keyboard chord) over the
  selected lines (a column-0 selection end excluded), or the
  whole buffer when nothing or a single line is selected —
  empty and whitespace-only (spaces/tabs) lines removed,
  non-empty lines exact, trailing-newline final empty line
  never a removal candidate so the trailing newline is
  preserved, a BOM-plus-whitespace first line removed with
  the BOM reattached to the first surviving line at byte 0,
  all-empty scope collapsing to one empty line (a lone BOM
  when a BOM was present), caret/selection following
  surviving lines with columns clamped, nothing to remove a
  clean no-op, status line reporting the removed count, one
  undo step, refusing behind an overlay/bar/confirm like the
  other line ops. Convert indentation landed:
  command-palette-only to spaces/tabs (no keyboard chord,
  like VS Code) over the whole buffer — only each line's
  leading whitespace run converts (to spaces, each tab
  expands to the next multiple-of-4 column counting what
  precedes it; to tabs, every group of four consecutive
  spaces becomes one tab, leftover spaces and existing tabs
  stay and an existing tab resets the space count),
  blank/all-whitespace lines skipped entirely,
  interior/trailing whitespace untouched, a BOM pinned at
  byte 0 and never counted as indentation with the
  indentation after it still converting, caret/selection
  rows unchanged with columns mapped through the conversion
  and direction preserved, unchanged indentation a clean
  no-op, one undo step, refusing behind an
  overlay/bar/confirm like the other line ops. Select
  line(s) landed: command-palette-only
  (Ctrl/Cmd+L toggles the agent panel, so there is no chord
  for it) whole-line selection — the caret line, or every
  line the selection touches (a column-0 selection end
  excluded until the selection is in whole-line form) —
  with each repeat expanding one line downward to the end
  of the final line, reversed selections normalizing
  anchor-first, a BOM at byte 0 never included, and no undo
  step or dirtying, refusing behind an overlay/bar/confirm
  like the other line ops. Jump to matching bracket landed:
  `Ctrl/Cmd+Shift+\` (also in the command palette) moves the
  caret from on/after a bracket onto its matching bracket
  character, reusing the exact scan bracket highlighting
  uses — same candidate priority (under the caret first),
  same string/comment inertness, same scan cap — so the
  jump always lands on the highlighted pair's mate and
  repeating it toggles between the ends; the selection
  collapses to the target (the caret end names the
  bracket), no matching bracket is a clean status-note
  no-op, and jumping never dirties the buffer or records
  an undo step, refusing behind an overlay/bar/confirm
  like the other ops. Transform case: command-palette-only
  uppercase/lowercase/title case (no keyboard chord, like
  VS Code) over the selection exactly as selected, or the
  word at the caret when nothing is selected (an internal
  apostrophe joins the word; no word at the caret is a clean
  status-note no-op) — ASCII letters only, non-ASCII passes
  through unchanged, title case keeps `don't` as `Don't`
  and `hello_world` as `Hello_world`, a BOM at byte 0 is
  never altered or included, already-in-case records no
  undo step and does not dirty, caret/selection are
  preserved, one undo step per change, refusing behind an
  overlay/bar/confirm like the other ops; the command
  palette now lists every command on an empty query (61,
  toggle-block-comment, delete-to-start/end-of-line, transpose-characters, reverse-lines, remove-empty-lines, convert-indentation, transform, zoom, theme, line-numbers,
  auto-closing, bulk tab-close, reopen-closed-tab, move-tab, save-all-files and expand/shrink-selection commands included) instead
  of capping
  results at 30 and dropping the tail. Editor font zoom
  landed: Ctrl/Cmd+= in, Ctrl/Cmd+- out, Ctrl/Cmd+0 reset
  (also Zoom In/Out/Reset in the command palette), 9-24pt
  around the 13pt default, editor surface and gutter only,
  line height font+5 with click mapping, wheel, rendered
  window and visible-line count all deriving from it;
  view-only, and the size persists across restarts in the
  settings file (`editor_font_pt`, merged into existing
  text so unknown keys/comments survive; see Themes +
  settings UI above for what remains). Like the Alt
  move/copy parity
  above, join lines, sort lines, reverse lines, convert indentation,
  select line(s), jump
  to matching bracket, transform case, editor zoom and
  settings persistence, the light/dark theme toggle, the
  line-numbers toggle, auto-closing brackets/quotes and
  bulk tab close (Close other tabs / Close saved tabs in
  the command palette; unsaved tabs are never closed
  silently) and reopen closed tab (Ctrl/Cmd+Shift+T, also
  in the command palette; last 10 closed tabs snapshotted
  in memory only, discarded unsaved text restored dirty,
  bulk closes record in tab order so the rightmost closed
  tab reopens first, already-open paths switch instead of
  duplicating, workspace switch clears the stack) are in the downloadable v0.3.0-dev binaries (the 317-test build).
  Move tab left/right (Ctrl/Cmd+Shift+PageUp/PageDown, also
  in the command palette; the active tab swaps with its
  neighbour and stays active, contents/dirty state/caret/
  selection/undo untouched, clean no-op at either edge,
  refusing behind an overlay/bar/confirm), Close all tabs
  (command palette; unsaved tabs are never closed silently,
  so they stay open and the status line reports how many
  were kept), Save all files (command palette only — no
  keyboard chord; dirty tabs saved in tab order past
  failures through the external-change guard, clean tabs
  not rewritten, status reports saved/not-saved counts with
  the first failure, second run overwrites the armed
  external states, refusing behind an overlay/bar/confirm),
  Expand selection (command palette only —
  Shift+Alt/Option+Right already extends the selection by
  word, so no chord is invented; one stage per invoke:
  word at the caret under the transform-case word
  definition, then the full content of the line(s)
  touched — trailing newline not included, a column-0 end
  does not touch that line — then the whole buffer; no
  word at the caret goes straight to line content, an
  empty caret line to the whole buffer, the select_lines
  form expands to the whole buffer rather than shrinking,
  a BOM at byte 0 is never included, reversed selections
  normalize, and expanding never dirties or records an
  undo step, refusing behind an overlay/bar/confirm),
  and Shrink selection (command palette only —
  Shift+Alt/Option+Left already extends the selection by
  word, so no chord is invented; walks the recorded expand
  stages back one per invoke to the original caret,
  restoring the exact pre-expand caret/anchor/goal, and
  refuses — clearing the recorded history, capped at 50 —
  unless the buffer is back in exactly the state the expand
  left, so a recorded step is never restored stale; never
  dirties, records no undo step, leaves redo alone,
  refusing behind an overlay/bar/confirm),
  Remove empty lines (command palette only; empty and
  whitespace-only lines in the selection, or the whole
  buffer when nothing or a single line is selected;
  merged, unreleased), Toggle block comment (command
  palette only; wraps/unwraps the selection or caret line
  in the file type's block-comment tokens, refusing when
  the target already contains the closing token or `--`
  would land inside an HTML/XML comment; merged,
  unreleased), and Delete to start/end of line (command
  palette only; caret to the caret line's edge, or
  exactly the selection like delete word, BOM never
  deleted, character count in the status line; merged,
  unreleased), and Transpose characters (command palette
  only; characters around the caret swapped, repeat
  drags one right, last two at the line end, selection
  a clean no-op, BOM never moved; feature branch, not
  yet merged)
  are unreleased for the next prerelease and are
  not in the downloadable v0.3.0-dev binaries (the 317-test
  build). Expand/Shrink selection (palette-only staged
  widening and its recorded-history walk back)
  and the first-open star banner (Star / Dismiss,
  persisted `star_banner = dismissed`, never again after
  either), Star on GitHub / Send feedback / Report a bug
  palette commands (allowlisted fixed URLs, no-shell
  platform opener, prefilled issue form with editable
  version/OS placeholders), the manual-only Check for
  updates (one GitHub releases API GET, semver-style
  comparison including -dev prereleases, Open latest
  release action; no startup check, no auto-download/
  install, no telemetry), and in-app notifications
  (dismissible banner stack, info auto-expires, errors
  persist until dismissed, Toggle notifications persisted
  as `notifications = on|off`) are likewise unreleased;
  the test count in this tree is now 370.
  Go to line landed: Ctrl/Cmd+G bar accepting `N`, `N:col`,
  `:N`, `:N:col` with 1-based byte columns consistent with the
  buffer caret, clamped to the buffer, Esc cancels; also in the
  command palette. Bracket matching landed: caret on/after `()[]{}` highlights
  the pair (and `Ctrl/Cmd+Shift+\` jumps to its mate, above),
  stack-based nesting, 100k-byte scan cap per recompute,
  result cached per tab by buffer revision/caret/extension so
  frames never rescan. Same-line string/comment brackets are
  inert, including Rust raw strings (raw C-strings included),
  C++ raw strings, Swift raw strings and C/C++ multi-character
  literals; JS/TS template and Blood string interpolation
  brackets count as code; Python f-string expressions count as
  code while format-spec literal text stays inert and nested
  fields inside the spec count as code again; recognised
  JSX/TSX elements are tracked so children-text apostrophes do
  not open a string while attribute/expression strings stay
  inert; prose files have no comments. Remaining limits:
  block-comment and multi-line string/raw/template interiors on
  later lines still count as code, JS/Swift regex-literal
  brackets count as code, interpolation in other languages
  (C#, Kotlin, Scala, Ruby) is not understood and Swift
  interpolation is inert whole with its string, JSX children
  text on later lines is scanned as JS (with a `don't`-style
  apostrophe fallback), and generic JSX components are not
  recognised — see core/brackets.blood header.)
- **Extensions:** deliberately late. First a stable internal plugin
  surface (commands, panels) proven by built-ins; a public extension
  API only with a sandboxing story that preserves approval-first.
- **Debugger:** DAP client after LSP proves the subprocess/protocol
  layer.
- **Signed/notarized builds + auto-update:** macOS notarization,
  Windows signing, signed release artifacts, in-app update check.
  Until then every build is labelled unsigned/unnotarized.
  (Packaging prep landed: artifact naming, SHA256SUMS, install
  scripts — see packaging.md. Signing and a production release
  remain open.)
- **Agent depth:** multi-file context selection, tool use with per-tool
  approval — each addition keeps the rule: no silent
  writes, no silent commands. (Session history landed: bounded
  asks+prose, sensitive exchanges excluded.)

## Explicit non-goals (for now)

- **Not an Electron/web wrapper.** Native Blood `ui` shell only.
- **No hosted/cloud IDE, no accounts, no telemetry.** BYOK, local-first.
- **No bundled model or API keys.** The user brings their own endpoint.
- **No auto-apply / autonomous agent mode.** Approval-first is the
  product; "yolo mode" is not on this roadmap.
- **No extension marketplace** in v0.1/v0.2 (see above).
- **No claim of VS Code/Zed feature parity.** Lightweight is the point:
  fast to open, small surface, honest about limits.
- **No custom domain / paid infrastructure yet.** GitHub Pages until
  there's a release worth pointing a domain at.
- **No Windows parity promise** while upstream `ui` is experimental;
  Windows gets CI builds and honest labelling, not guarantees.
