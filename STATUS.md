# Vein — project status

Updated: 2027-01-02. Version: **0.3.0-dev** (development prerelease).

Vein (brand **vein.code**) is a lightweight agentic IDE being built in
[Blood](https://github.com/anomalyco/blood) 0.0.23 — native window, no
Electron, bring-your-own-key agent with approval-first edits. It is an
independent project, not affiliated with Anomaly or with other projects
named "Vein" in the Blood ecosystem.

- Repo: https://github.com/californiaAlmonds/vein-code
- Site: https://californiaalmonds.github.io/vein-code/
- `main` is branch-protected; changes land via feature branch + PR.

## Current state

PRs #1–#42 are merged to `main`: the v0.1 core and native shell,
find-in-files, the run-command deadline, the dirty-quit guard, the
README/site sync, the roadmap hardening, bracket matching
(PR #8), go-to-line (PR #9), and duplicate/move lines with the
backup-tail sensitive-path classifier (PR #10), toggle line
comment (PR #11), delete line(s) (PR #12), indent/outdent
line(s) (PR #13), Tab/Shift+Tab indent parity (PR #14), and
word motion/deletion (PR #15), insert line below/above
(PR #16), the v0.2.0-dev release (PR #17), Alt/Option
move/copy line(s) (PR #18), join lines (PR #19), sort
lines (PR #20), the scrolling palette/quick-open window
(PR #21), run-panel command-history recall (PR #22), select
line(s) (PR #23), jump to matching bracket (PR #24),
transform case (PR #25), editor font zoom (PR #26), settings persistence (PR #27), light/dark theme (PR #28), line-numbers toggle (PR #29), auto-closing brackets/quotes (PR #30), convert indentation (PR #31), close other/saved tabs (PR #32), reverse lines (PR #33), reopen closed tab (PR #34), the v0.3.0-dev release (PR #35), move tab left/right + close all tabs (PR #36), save
all files (PR #37), expand selection (PR #38), the star
banner, feedback/bug links, manual update check and in-app
notifications (PR #39), README badges (PR #40), shrink
selection (PR #41), and remove empty lines (PR #42) are
on `main`, CI is green on Linux, macOS (Apple Silicon), and
Windows, and screenshots
live in `assets/`.
A **v0.3.0-dev development prerelease is live** at
https://github.com/californiaAlmonds/vein-code/releases/tag/v0.3.0-dev
with **unsigned** Linux/macOS/Windows executables attached individually (no zip archives)
(macOS also unnotarized). It is a development prerelease for
trying the editor, **not a production or 1.0 release**, and the
documented security residuals below remain blocking for any
production or security-hardened claim.

Alt/Option+Up/Down move line(s), Shift+Alt/Option+Up/Down copy
line(s), join lines (Ctrl/Cmd+Shift+J), sort lines, reverse
lines and convert indentation to spaces/tabs (command palette),
select line(s) (command palette), the scrolling
palette/quick-open window, and run-panel
command-history recall (plain Up/Down), jump to matching bracket
(`Ctrl/Cmd+Shift+\`, also in the command palette), transform
to uppercase/lowercase/title case (command palette), editor
font zoom (Ctrl/Cmd+= / - / 0, also in the command palette),
settings persistence for the editor font size (below), the
light/dark theme toggle (Toggle theme in the command
palette, persisted as `theme = light|dark` in the same
settings file), the line-numbers toggle (Toggle line
numbers in the command palette, on by default, persisted
as `line_numbers = on|off` in the same settings file),
auto-closing brackets/quotes (Toggle auto-closing brackets
in the command palette, on by default, persisted as
`auto_close = on|off` in the same settings file), bulk tab
close (Close other tabs / Close saved tabs in the command
palette; unsaved tabs are never closed silently — they stay
open and the status line reports how many were kept, the
active tab keeps its identity when it survives), reopen
closed tab (Ctrl/Cmd+Shift+T, also Reopen closed tab in the
command palette; the last 10 closed tabs are snapshotted
in memory only — a discarded unsaved tab reopens dirty
with its unsaved text, caret/selection, scroll and
save-guard baseline, bulk closes record in tab order so
the rightmost closed tab reopens first, an already-open
path switches instead of duplicating, and a workspace
switch clears the stack), and
the 317-test count are in the downloadable v0.3.0-dev binaries (new since the 244-test v0.2.0-dev build).
Move tab left/right (Ctrl/Cmd+Shift+PageUp/PageDown, also
Move tab left / Move tab right in the command palette; the
active tab swaps with its neighbour and stays active,
contents, dirty state, caret/selection and undo history
untouched, clean no-op at either edge or with fewer than
two tabs, refusing behind an overlay/bar/confirm like the
other tab ops), Close all tabs (command palette;
unsaved tabs are never closed silently — they stay open
and the status line reports how many were kept), Save
all files (command palette only — VS Code's Ctrl+K S chord
sequence cannot be expressed, so no chord is invented;
dirty tabs are saved in tab order past failures through
the same external-change guard as single Save, clean tabs
are not rewritten, the status line reports saved and
not-saved counts with the first failure, and a second run
overwrites exactly the external states the first armed),
Expand selection (command palette only; word, then
line(s) content, then whole buffer, one stage per
invoke, never dirties), Shrink selection (command
palette only; walks the recorded expand stages back to
the original caret, refusing and clearing its history
unless the buffer is in exactly the state the expand left),
Remove empty lines (command palette only; empty and
whitespace-only lines in the selected lines, or the whole
buffer when nothing or a single line is selected, trailing
newline preserved, BOM pinned at byte 0, status line
reports the removed count, nothing to remove a clean
no-op), Toggle block comment (command palette only;
wraps/unwraps the selection, or the caret line when
nothing is selected, in the file type's block-comment
tokens — `/* */`, `<!-- -->`, `{- -}`, `(* *)`, Lua
`--[[ ]]` (levelled `--[==[ ]==]` forms not recognised;
wrapping one is safe) — selection kept on the same text,
a target already containing the closing token refused
with nothing changed, as is a wrap putting `--` inside
an HTML/XML comment (ill-formed XML, refused uniformly
across that family; unwrapping an existing
`--`-containing comment stays allowed), blank caret
line and no-block-comment types clean no-ops, BOM
pinned at byte 0), Delete to start of line / Delete
to end of line (command palette only; from the caret
to the caret line's edge, never crossing or deleting
the newline, a non-empty selection deleting exactly
the selection like delete word, a BOM at byte 0 never
deleted or displaced, the status line reporting the
character count, a caret already at the edge a clean
no-op, one undo step per change; merged, unreleased),
Transpose characters (command palette only; swaps the
characters around the caret, caret landing after the pair
so a repeat drags one character right, the last two
swapping at the line end, whole multibyte characters, a
selection/line start/short line a clean no-op preserving
redo, a BOM at byte 0 never moved, one undo step; on its
feature branch, not yet merged), the
first-open star banner (Star / Dismiss, persisted as
`star_banner = dismissed` in the settings file, never
shown again after either), Star on GitHub / Send feedback
/ Report a bug palette commands (fixed allowlisted GitHub
URLs opened via the platform opener with no shell;
feedback/bug open a prefilled issue form with editable
version/OS placeholders, Vein sends nothing), the manual
Check for updates palette command (one GET to the GitHub
releases API via the hardened curl pattern, newest tag
compared semver-style including -dev prereleases, update
banner row with Open latest release; **no startup check,
no auto-download/install, no telemetry** — the request
carries only an Accept header and a `Vein/<version>`
User-Agent), and in-app notifications (dismissible banner
stack under the tab bar for update/save/agent/run
outcomes; info auto-expires, errors persist until
dismissed, capped and deduped, no OS notification
permission; Toggle notifications in the palette, persisted
as `notifications = on|off`, status line unaffected) are
unreleased for the next prerelease, as is the 370-test
count below; they are not in the downloadable v0.3.0-dev
binaries, which are the 317-test build.

What exists:

- **Core logic** (`core/`, pure, no host capabilities): buffer with
  undo, file-tree model, syntax lexer, diff/patch, path-traversal
  guard, fuzzy match, workspace search core, bracket matching
  and jump-to-matching-bracket target (one shared scan: the
  caret on/after a bracket names the highlighted pair, and
  the jump lands on the mate's byte column, so repeating it
  toggles; string/comment brackets stay inert),
  agent proposal parsing, go-to-line parsing/clamping,
  duplicate/move/delete lines, indent/outdent lines
  (four-space unit matching the Tab key; outdent removes a
  leading tab or up to four spaces; blank lines skipped in
  both directions, a shebang line indents like any other, a
  BOM first line is skipped),
  word motion/deletion (word = letters/digits/underscore and
  non-ASCII runs, punctuation is its own stop, whitespace
  deletion stops after one newline, a BOM is never deleted),
  delete to start/end of line (caret line only, the newline
  never crossed or deleted, a non-empty selection deleting
  exactly the selection like delete word except that a
  byte-0 BOM is never deleted, characters deleted returned
  for the status line, a caret at the edge or a BOM-only
  selection a clean no-op with redo preserved, goal column
  reset to the caret, one undo step; unreleased),
  transpose characters (characters around the caret
  swapped, caret after the pair so a repeat drags one
  right, last two at the line end, whole multibyte
  characters, a selection/line start/short line a clean
  no-op with redo preserved, a byte-0 BOM never moved,
  goal column reset, one undo step; unreleased),
  insert line below/above (new line inherits the caret line's
  indentation, caret at its end, selection cleared, BOM stays
  at byte 0),
  join lines (selected lines, or the caret line with the next,
  collapse into one; edge whitespace trimmed, blank lines
  dropped, caret at the first join boundary, selection cleared,
  BOM stays at byte 0, last line is a clean no-op),
  sort lines ascending/descending (selected lines, or the whole
  buffer when nothing or a single line is selected; plain
  case-sensitive lexicographic order, indentation in the key,
  blank lines first ascending, stable, trailing newline never
  moved, BOM pinned at byte 0, already-sorted is a clean
  no-op, caret/selection keep their rows with columns clamped),
  reverse lines (selected lines, or the whole buffer when
  nothing or a single line is selected; trailing newline
  never moved, BOM pinned at byte 0, palindromic block is a
  clean no-op, caret/selection keep their rows with columns
  clamped, one undo step),
  remove empty lines (selected lines, or the whole buffer
  when nothing or a single line is selected, a column-0
  selection end excluded; empty and whitespace-only
  (spaces/tabs) lines removed, non-empty lines exact,
  trailing newline preserved, a BOM-plus-whitespace first
  line removed with the BOM reattached to the first
  surviving line at byte 0, all-empty scope collapsing to
  one empty line (a lone BOM when a BOM was present),
  caret/selection following surviving lines with columns
  clamped, nothing to remove a clean no-op, one undo step;
  unreleased),
  convert indentation to spaces/tabs (whole buffer; only
  each line's leading whitespace run converts — to spaces,
  each tab expands to the next multiple-of-4 column counting
  preceding leading spaces/tabs; to tabs, every group of
  four consecutive spaces becomes one tab, leftover spaces
  and existing tabs stay and an existing tab resets the
  consecutive-space count; blank/all-whitespace lines are
  skipped entirely, interior/trailing whitespace untouched,
  a BOM pinned at byte 0 and never counted as indentation
  with the indentation after it still converting,
  caret/selection rows unchanged with columns mapped
  through the conversion and direction preserved, unchanged
  indentation a clean no-op with no undo step or dirtying,
  one undo step per change),
  select line(s) (caret line, or the lines a selection
  touches, selected whole with the newline included;
  repeating expands one line downward to the end of the
  final line, a column-0 selection end excludes that line
  until the selection is in whole-line form, reversed
  selections normalize anchor-first, a BOM at byte 0 is
  never included, and selecting records no undo step and
  does not dirty the buffer),
  expand selection (word at the caret, then full content
  of the line(s) touched, then whole buffer; no word at
  the caret goes straight to line content, an empty caret
  line to the whole buffer, a column-0 selection end does
  not touch that line, the select_lines form goes to the
  whole buffer rather than shrinking, a BOM at byte 0 is
  never included and a BOM-including select_all already
  counts as whole, reversed selections normalize, and
  expanding records no undo step and does not dirty; each
  successful expand records its exact pre/post caret/anchor
  state and revision, capped at 50),
  shrink selection (walks the recorded expand stages back
  one per invoke, restoring the exact pre-expand caret,
  anchor direction and goal column to the original caret;
  only recorded expands shrink, and unless the buffer is
  back in exactly the state the expand left (same revision,
  caret, anchor and goal) it refuses and clears the history
  instead of restoring a stale position; shrinking records no undo step, does not dirty,
  and leaves redo alone),
  transform case (uppercase/lowercase/title case over the
  selection exactly as selected, or the word at the caret
  when nothing is selected — an internal apostrophe joins
  the word, no word at the caret is a clean no-op; ASCII
  letters only, non-ASCII passes through unchanged and
  counts as its word's letter for title case, so `ÉLAN`
  titles to `Élan`, and non-ASCII punctuation likewise
  counts as a word character, so curly quotes/em dashes
  do not start a title word; title words are letter/digit/underscore/
  non-ASCII runs plus a flanked apostrophe, so `don't` ->
  `Don't` and `hello_world` -> `Hello_world`; a BOM at
  byte 0 is never altered or included, already-in-case is a
  clean no-op with no undo step or dirtying, caret/selection
  preserved exactly, one undo step per change),
  toggle line comment (token by file type:
  `//`, `#`, `--`, `;`, `%`; tokens align at the minimum indent,
  blank lines and a shebang first line are skipped, file types
  with no line comment are a clean no-op),
  toggle block comment (token pair by file type: `/* */`
  for the `//` family minus Blood and Zig, which have no
  block comment, plus css/sql; `<!-- -->` for
  html/xml/svg/Markdown; `{- -}` for hs/lhs/purs/idr/elm;
  `(* *)` for ml/mli/fs/fsx/fsi; `--[[ ]]` for Lua
  (levelled `--[==[ ]==]` forms not recognised or
  unwrapped, wrapping one safe); anything else a clean
  no-op rather than a guess; wraps/unwraps the selection
  or caret line, markers recognised inside or immediately
  outside the target, a target containing the closing
  token refused, a wrap putting `--` inside an HTML/XML
  comment refused uniformly across that family
  (HTML/Markdown included; unwrapping an existing
  `--`-containing comment allowed), one undo step),
  auto-closing brackets/quotes (typed `(`/`[`/`{` and
  quotes insert the pair with the caret between the halves;
  a typed closer/quote overtypes the same character after
  the caret with no text change or undo step; an
  opener/quote typed over a selection wraps it and keeps
  it selected; Backspace between a matching pair deletes
  both halves, including a pre-existing pair; a quote
  pairs only between non-word neighbours (a non-ASCII
  neighbour counts as a word neighbour), so `don't`
  keeps its apostrophe and a closing quote after a word
  stays single; angle brackets never pair; a BOM at byte
  0 is never wrapped or displaced; one undo step per pair
  insert/wrap/pair-delete).
- **Native shell** (`app/`): window, file tree, tabs, editor surface
  (Vein owns its buffer — Blood 0.0.23's editor widget cannot expose
  edited text to the app), command palette, find-in-file,
  go-to-line (Ctrl/Cmd+G, `N` or `N:col`, 1-based byte columns),
  toggle line comment (Ctrl/Cmd+/), toggle block comment
  (command palette only), duplicate line(s)
  (Ctrl/Cmd+Shift+D, or Shift+Alt/Option+Up/Down copying
  line(s) up/down), move line(s) (Alt/Option+Up/Down, or
  Ctrl/Cmd+Shift+Up/Down) and
  delete line(s) (Ctrl/Cmd+Shift+K),
  indent/outdent line(s) (Ctrl/Cmd+] / Ctrl/Cmd+[),
  all also in the command palette and refusing behind an
  overlay/bar/confirm; editor Tab with a selection indents
  and Shift+Tab outdents, refusing behind palette/help/confirm
  but working beside the find/go-to-line/search bars, like
  typing; word motion/deletion keys
  use the same editor guard, and delete-word is also in the
  command palette behind the stricter bar guard; delete to
  start/end of line is palette-only (no keyboard chord)
  behind the same guard, with the character count in the
  status line and a nothing-to-delete status-note no-op;
  transpose characters is likewise palette-only behind
  the same guard, with a nothing-to-transpose
  status-note no-op;
  insert line below/above (Ctrl/Cmd+Enter /
  Ctrl/Cmd+Shift+Enter) is in the command palette and refuses
  behind an overlay/bar/confirm like the other line ops; join
  lines (Ctrl/Cmd+Shift+J, plain Ctrl/Cmd+J still toggles the
  run/git panel) is likewise in the command palette behind the
  same guard; sort lines ascending/descending and reverse
  lines are palette-only (no keyboard chord, like VS Code)
  behind the same guard;
  convert indentation to spaces/tabs is likewise palette-only
  behind the same guard, with a status-note no-op when the
  indentation is unchanged;
  select line(s) is likewise palette-only behind the same
  guard (Ctrl/Cmd+L toggles the agent panel, so there is
  no chord for it) and expands the whole-line selection
  one line downward per repeat; expand selection is
  likewise palette-only behind the same guard
  (Shift+Alt/Option+Right already extends by word) and
  widens word to line(s) content to whole buffer, one
  stage per invoke, with a status-note no-op at the whole
  buffer; shrink selection is likewise palette-only behind
  the same guard (Shift+Alt/Option+Left already extends
  the selection by word) and walks the recorded expand
  stages back, with a status-note no-op when nothing
  recorded still matches; jump to matching bracket
  (`Ctrl/Cmd+Shift+\`, also in the command palette) is
  behind the same guard, collapses the selection onto the
  matching bracket, and is navigation only — no dirtying,
  no undo step, and a clean status-note no-op when there
  is no matching bracket here; transform to
  uppercase/lowercase/title case is palette-only (no
  keyboard chord, like VS Code) behind the same guard,
  acting on the selection or the word at the caret, with a
  status-note no-op when there is nothing to transform;
  editor font zoom (Ctrl/Cmd+= in, Ctrl/Cmd+- out,
  Ctrl/Cmd+0 reset, also Zoom In/Out/Reset in the command
  palette) scales only the editor surface and gutter,
  9-24pt around the 13pt default with line height font+5,
  and click mapping, wheel scrolling, the rendered window
  and the visible-line count all derive from that line
  height (the visible-line count is estimated from the
  default window size and open chrome until the first
  editor key/click/wheel measures the real rect, so a
  resized window can make it briefly approximate);
  view-only (never dirties,
  never disarms an armed confirm, no overlay/bar/confirm
  guard — while help is open no global chord is registered,
  so it cannot zoom behind help), bounds named in
  the status line instead of a silent no-op, and the size
  persists across restarts: loaded at startup and saved
  whenever it actually changes, in a plain settings file
  (`$XDG_CONFIG_HOME/vein/settings`,
  `~/.config/vein/settings`, or `%APPDATA%\vein\settings`
  on Windows — first readable wins, and a save writes back
  to the file that was loaded rather than splitting state
  across candidates) under the `editor_font_pt` key,
  separate from the agent config file that holds the API
  key, which settings code never reads or writes; saving
  merges into existing text (unknown keys, comments and
  CRLF preserved, duplicate font lines collapsed), a
  symlinked settings file or `vein` directory is refused
  rather than followed, reads are capped at 64 KiB, writes
  are atomic, and a failed save is silent (the zoom still
  applies in memory); the light/dark theme toggle (Toggle
  theme in the command palette, dark by default) recolours
  the themed surfaces — editor, chrome, panels, syntax, selection,
  caret, find and bracket treatments, with computed contrast
  ratios documented in app/theme.blood — is view-only like
  zoom, and persists as `theme = light|dark` in the same
  settings file under the same merge/symlink rules, each
  key's save preserving the others (text fields take no
  style argument upstream, so their colours follow the
  upstream `ui` defaults in both themes); the line-numbers
  toggle (Toggle line numbers in the command palette, on
  by default) is view-only like zoom/theme, collapses the
  gutter to an 8pt left padding when off (no numbers, no
  empty gutter; click mapping derives from the same gutter
  width, so columns follow at every zoom size), and
  persists as `line_numbers = on|off` in the same settings
  file under the same merge/symlink rules; auto-closing
  brackets/quotes (on by default; Toggle auto-closing
  brackets in the command palette) pairs typed openers and
  quotes as described under Core logic, with quotes
  additionally off in prose files (.txt/.text/.log) where
  a typed quote is punctuation (pair-backspace between
  quotes is likewise plain backspace there, while bracket
  pairs still delete both halves), brackets pairing
  everywhere, and no string/comment awareness or
  Enter-expansion between `{}` yet; the toggle is
  typing-behaviour only (never edits or disarms an armed
  confirm by itself, and an overtype step does not disarm
  either — only an actual text change does) and persists
  as `auto_close = on|off` in the same settings file under
  the same merge/symlink rules;
  command palette and quick-open render a 14-row window that
  follows the selection with minimal scrolling (stored window
  top, reset on open/query change, defensively re-clamped in
  draw so the selected row is always visible; row clicks carry
  the real result index) and lists every command on an empty
  query (61 today — the result limit is the command count,
  so no command is dropped past a fixed cap; quick-open
  files still cap at 30), PageUp/PageDown jump one window and
  Home/End jump to the first/last result — in the palette
  Home/End navigate the list instead of moving the query
  field's text caret, as in VS Code — and the hint line shows
  the 1-based position (naming the page keys on overflow);
  find-in-files, agent panel, run panel (plain Up/Down recalls
  earlier run-panel commands — in-memory only, capped at 100,
  consecutive duplicates suppressed, draft restored past the
  newest, agent-approved commands not recorded, Clear and
  workspace switch drop it), git panel.
- **Agent layer:** OpenAI-compatible BYOK endpoint from env/local
  config outside the repo; current file (+ selection) as context;
  proposed edits render as a diff and are written only on Apply;
  proposed commands are shown verbatim and run only on Approve.
- **CI:** GitHub Actions matrix for Linux, macOS (Apple Silicon), and
  Windows (experimental upstream), installing Blood 0.0.23 from
  official release assets; green on all three OSes.
- **Roadmap hardening:** child-environment scrubbing,
  the external-change save guard, bounded agent history, packaging
  scripts, informed diff approval (paged diff, Apply locked until
  fully viewed), per-send nonce delimiters around untrusted
  context, save newline-style/mode preservation, approval-gated
  read-only agent search, and render virtualization.

## Verified

- `blood check` passes.
- **370 tests pass in this tree** (223 core + 147 app, headless;
  unreleased — downloadable v0.3.0-dev binaries are the
  317-test build).
- Linux release build produced locally: **2.5 MB** binary,
  `--version` reports `0.3.0-dev`.
- v0.1 polish pass: editor
  caret/selection/find backgrounds actually render (highlight
  segments are wrapped in surface rows — `v.text` paints no
  background in Blood 0.0.23) with exact segment spacing; Banner A
  neutral identity (branch mark, no blood-drop glyph, square
  corners, ghost top-bar buttons); workspace switch clears the
  agent proposal/base/armed confirm; git never runs on workspace
  open — the GIT panel is an explicit per-workspace trust opt-in,
  and that run is hardened (`-c core.fsmonitor=`,
  `--attr-source=<empty tree>` on git ≥ 2.40 so in-tree
  .gitattributes cannot select clean/smudge/process filter,
  diff, or textconv drivers, `-c core.attributesFile=`,
  `--no-ext-diff`, `--no-textconv`, `--ignore-submodules=all`,
  `--no-optional-locks`; residuals: `.git/info/attributes` is
  still consulted and git < 2.40 has no `--attr-source`, so only
  open the GIT panel in a workspace you trust; filtered files
  such as LFS pointers may show as modified); sending a sensitive
  open file (.env, keys) as agent context needs a second Send on
  the exact armed context (empty input never arms; tab
  switch/close, file/ask edits, and panel Clear disarm); primary
  buttons are white on #b92e34 (6.0:1, WCAG AA); help Esc/F1/
  Ctrl+? are single-handler; diff preview shows +N/-M;
  Ctrl+Tab / Ctrl+H / Ctrl+` / Ctrl+/ (comment; help moved to
  Ctrl+?/F1), agent Enter-to-send, duplicate-tab disambiguation,
  run-output history with Clear, git filename click-to-open.
  Verified by screenshot under Xvfb + lavapipe (welcome, caret,
  selection, find, palette, help, agent, run/git panels).
- Roadmap pass: child processes
  (run/git/agent curl) inherit only an allowlisted environment —
  the BYOK key and other secrets never reach a child; save
  refuses to silently overwrite an external change (warn, then
  confirm overwrites that exact state; deletion/unreadable
  included); bounded multi-turn agent history (asks + prose
  only, sensitive-context exchanges excluded, Clear/workspace
  switch drop it); buffer dirty() is O(1) by revision (bench:
  200k dirty() calls on a clean 5,000-line buffer, user time
  18.6s -> 5.1s including test compile both sides); packaging
  prep (scripts/package.sh/.ps1, checksums, install.sh/.ps1,
  docs/packaging.md) with unsigned/unnotarized honesty intact.
- Roadmap-next pass: diff preview
  is paged with Apply locked until the full diff is viewed and
  bidi/control characters escaped; agent context is wrapped in
  per-send nonce untrusted-data delimiters; save preserves
  newline style and file mode; approval-gated read-only agent
  search (paths classified sensitive excluded — best-effort
  name classifier, see Known limits — results held until next
  Send); editor/tree/transcript/diff rendering virtualized.
- Bracket matching: caret on or
  immediately after `()`, `[]` or `{}` highlights the pair
  (bright accent glyph on a weak accent tint; caret/selection/
  find keep priority). Core scan is stack-based over all three
  types (interleaved mismatch = no pair), multi-line, byte-column
  coordinates, capped at 100,000 bytes scanned per recompute.
  The result is cached per tab, keyed by buffer revision, caret
  and extension, refreshed after each handled message; the draw
  path only reads the cache, so frames never rescan (a recompute
  still walks up to the cap once per caret/edit change — the cap
  bounds it, it is not free). Brackets inside strings/comments
  are inert, including same-line Rust raw strings (byte and
  raw C-string `cr#"..."#` forms included), C++ raw strings,
  Swift raw strings (`#"..."#`), and C/C++ multi-character
  literals (`'a)'`); brackets inside JS/TS template and Blood
  string interpolation count as code while the literal parts
  stay inert; in Python f-strings the expression counts as
  code, the format-spec literal part (fill brackets included)
  stays inert, and nested fields inside the spec count as code
  again; recognised JSX/TSX elements are tracked so apostrophes
  and quotes in children text do not open a string while
  attribute and expression-container strings stay inert;
  HTML/XML, SQL `--` and JSONC comments are inert; prose files
  (`.txt`/`.text`/`.log`) have no comments, and in prose, markup
  text and YAML an apostrophe glued to a word (`don't`) does
  not open a string while quoted spans stay inert (Markdown
  keeps its own rules, double-backtick code spans included).
  Classification is linear in line length (hash runs, nested
  JSX attribute containers, backtick runs). Limits:
  classification is per line, so brackets inside a block
  comment, multi-line string/raw string/template on lines after
  the opener line count as code (as do JS/Swift regex-literal
  brackets); interpolation in other languages (C#
  `$"..."`/verbatim `@"..."`, Kotlin/Scala/Ruby) is not
  understood and Swift interpolation is inert whole with its
  string; JSX children text on lines after the opening tag's
  line is scanned as JS (a `don't`-style apostrophe still does
  not open a string there, but `'tis (x)` can still mask a
  pair), generic JSX components are not recognised, and JSX in
  plain `.js`/`.ts` files is not tracked; unknown extensions
  still treat `'` as a string opener. A line longer than the
  cap (minified bundle) reports no pair and bracket matching
  adds no classification work for it — but the renderer still
  lexes each visible line
  for highlighting every frame, minified lines included
  (pre-existing, not bracket matching's doing).
- Agent transport hardening is in code: HTTPS enforced (plain HTTP
  only for `127.0.0.1`/`localhost` with an exact host boundary,
  userinfo rejected), newlines/control characters rejected in
  key/URL/model, curl `-q` + `--proto` allowlist + `--` before the
  URL, request body and `Authorization` curl config in OS temp files
  created exclusively (`CreateNew`/`O_EXCL`) with mode `0600`, deleted
  after the call. The key is never in argv or logs. (Stdin config is
  not used: Blood 0.0.23's `Command` cannot feed stdin.)

## QA summary

Vein is built with independent QA rounds: reviewers who did not write
the code check claims against implementation, probe the security
guards, and re-review fixes until they pass.

- Round 1 failed with six high-severity findings (documentation
  overclaiming the implementation, plus transport weaknesses).
- Rounds 2–4 landed fixes — transport hardening, proposal-fence
  gating, path canonicalization with a bounded, fail-closed search —
  each followed by independent re-review.
- A later blind QA round failed the roadmap hardening (an
  install.sh checksum substring bypass, sensitive-path classifier
  bypasses/false positives, and stale release copy). Each blind
  re-QA round's findings are fixed in the tree and re-reviewed,
  with merge gated on a passing round.

## Known limits (0.3.0-dev)

- Find-in-files UI is wired (Ctrl/Cmd+Shift+F; bounded walk, dirty
  buffers searched, case/whole-word toggles, click a hit to jump).
- No editor clipboard (text fields only): upstream `ui` exposes the
  clipboard only via a `Window` handle the `ui.run` callbacks never
  receive, and `ui.Effect` has no clipboard variant.
- Dirty-quit guard covers Ctrl/Cmd+Q and palette Quit (save-all /
  discard / keep editing); the window close button still cannot be
  vetoed — `ui.run` has no close-request hook upstream.
- Run panel renders the last 400 output lines (newest in view);
  there is no true scroll-to-end yet. Command-history recall
  (plain Up/Down) is in-memory only — it does not survive a
  restart, Clear, or a workspace switch, and agent-approved
  commands are not recorded in it.
- Agent and run panel are synchronous: the UI freezes during a call
  (agent up to the 120s curl timeout; run/approved commands are
  killed at a 60s deadline, git at 30s). No streaming, no mid-run
  cancel button yet.
- Windows support is experimental upstream in Blood; builds are
  unsigned (macOS also unnotarized), including the v0.3.0-dev
  prerelease executables.
- **Sensitive-path classification is best-effort by name.**
  `is_sensitive_path` flags known credential/CI/automation names
  (`.env*`, `.envrc` and its boundary variants (`.envrc.local`,
  `.envrc2`, `.envrc-old`), keys, `.git/` and its boundary
  variants, workflows/actions dirs incl. alternate spellings
  (`workflows2/`, `workflows-old/`) under `.github/`, `.gitea/`
  and `.forgejo/`, `action.yml` anywhere, kubeconfig variants,
  boundary-matched `service-account`/`service_account`,
  `compose`/`docker-compose` YAML incl. digit/underscore variants
  (`compose2.yml`, `docker-compose_prod.yml`), YAML under
  `.woodpecker/` (and its dir variants) plus `.woodpecker.yml`/
  `.drone.yml` incl. digit alternates (`.woodpecker2.yml`,
  `.drone2.yml`), pipeline YAML at any depth under `.buildkite/`
  (and dir variants), anything under `.buildkite/hooks/` (repo
  scripts the Buildkite agent executes), plus
  `buildkite`/`.buildkite` YAML files, `appveyor.yml`/`yaml` and
  `.appveyor.yml`/`yaml` files (both incl. digit/hyphen alternates
  and suffix-append tails like `appveyor.yml-bak`),
  YAML at any depth under `.gitlab/`, alternate
  credential homes `.ssh*`/`.aws*`/`.kube*`/`.gnupg*`/
  `.circleci*`/`.husky*`/`.vein*`, editor backup/swap spellings
  of any of these — `file~`, `#file#`, `.#file`, vim
  `.swp`/`.swo`/`.swn`, Kate/KWrite `.<name>.kate-swp` (both
  leading-dot readings, plus editor tails after the swap
  suffix) — classify as the inner name, ...), but a secret under an
  innocent name — `vault/data.json`, `notes.txt` — is not detected,
  so agent search exclusion and the Apply/Send confirms inherit
  that limit. Conversely some innocent names still confirm
  (`docs/setup/action.yml`, `docs/gh/hosts.yml`, `notes.age.md`):
  an extra confirm is accepted, a missed secret is the failure
  mode to watch. Exact public keys (`id_rsa.pub`) are exempt
  unless under a `.ssh*` directory. `.git*` is not prefix-matched
  (`.gitignore` and `.github/` issue templates are ordinary
  names); only `.git` itself and its
  `.`/`-`/`_`/digit variants (`.git.bak`, `.git-old`, `.git2`)
  flag, and non-credential dirs (`.github`, `.docker`, `.gitlab`,
  `.forgejo`, ...) likewise need a boundary, so `.githubfoo/` and
  `.dockerignore/` stay ordinary.
- Child processes get an allowlisted environment only (see
  architecture.md): `SSH_AUTH_SOCK` and proxy variables are
  scrubbed, so ssh-based git and proxied tools in the run panel
  need those set inline in the command.

## Security residuals

Real gaps, stated plainly (full detail in
[docs/architecture.md](docs/architecture.md)). Acceptable for the
current 0.3.0-dev development prerelease; **blocking for any
production release or security-hardened claim**:

- **Temp-file key window.** The API key briefly sits in an OS temp
  config file (owner-only `0600` on POSIX; temp-dir ACLs on Windows),
  deleted after the call. A sufficiently privileged or same-user
  local process could read it in that window.
- **TOCTOU symlink swap.** Workspace confinement checks are
  check-then-act; a concurrent local process swapping a parent
  directory for a symlink between check and write can redirect the
  write outside the workspace. Confinement does not hold under that
  attack.
- **Unicode/case aliasing and hardlinks.** Path matching folds ASCII
  case only, so Unicode/case variants and NTFS 8.3 names can alias a
  target the checks assessed under a different spelling; a hardlink
  to a sensitive file is indistinguishable by path, so the
  sensitive-path confirmation can be bypassed (the write replaces the
  workspace name rather than writing through the link on POSIX).
- **Approved commands are not sandboxed.** They start in the
  workspace directory but run with the user's full privileges.
  Explicit approval is the only control — read commands before
  approving them. Only Vein's own file writes are workspace-guarded.

## Next steps

1. Close or explicitly re-scope the security residuals before any
   production/security-hardened claim.
2. Editor clipboard and window-close veto (both wait on upstream
   `ui` surface); async agent/run with mid-run cancellation.
3. Signed/notarized builds and a production release once the
   above hold.
