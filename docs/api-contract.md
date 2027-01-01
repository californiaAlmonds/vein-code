# Core API contract (parallel-build agreement, 2026-12-28)

All core files: `namespace vein.core`. App files: `namespace vein`.
Core is pure (`caps: []`): no fs/process/env/net in core. If a signature
below proves impossible in Blood 0.0.23, keep the name/shape as close as
possible and flag the deviation in your report.

## branding.blood (core owner)
- `pub fn name() -> str` → "Vein"
- `pub fn brand() -> str` → "vein.code"
- `pub fn tagline() -> str` → "The lightweight agentic IDE written in Blood"
- `pub fn version() -> str` → "0.2.0-dev" (development prerelease; align at production release)

## buffer.blood (core owner)
Line-based text buffer with caret/selection in (line, col) byte columns.
- `pub struct Buffer { ... }` (fields priv; construct via `Buffer.from_text(text)`)
- `Buffer.from_text(move text: str) -> Buffer`
- `b.text() -> str` (join with \n; preserve trailing newline flag)
- `b.line_count() -> u64`, `b.line(i: u64) -> str` ("" if out of range)
- `b.caret() -> (u64, u64)`, `b.selection() -> Option<((u64,u64),(u64,u64))>` (normalized start<=end)
- `b.set_caret(line: u64, col: u64, extend: bool)` (clamps; extend grows selection)
- `b.insert(move text: str)` (replaces selection; handles \n; undoable)
- `b.backspace()`, `b.delete_forward()`, `b.newline()` (auto-indent: copy leading whitespace)
- `b.move_left/right/up/down(extend: bool)`, `b.home(extend)`, `b.end_key(extend)`
- `b.select_all()`, `b.selected_text() -> str`
- `b.undo() -> bool`, `b.redo() -> bool`
- `b.dirty() -> bool`, `b.mark_saved()`
- `b.find_all(needle: str) -> Vec<(u64, u64)>` (line, col) occurrences, case-sensitive; empty needle → []
- `b.replace_all(needle: str, move repl: str) -> u64` (count; one undo step)

## tree.blood (core owner)
- `pub struct Entry { name: str, path: str, is_dir: bool, depth: u64, expanded: bool }`
  (path = workspace-relative, "/" separators)
- `pub fn sort_entries(mut entries: Vec<Entry>)` dirs first, then name asc (case-insensitive)
- `pub fn is_ignored(name: str) -> bool` (.git, target, node_modules, .blood, .DS_Store, ...)
- `pub fn fuzzy_score(query: str, candidate: str) -> Option<i64>` subsequence match, higher better; None = no match
- `pub fn fuzzy_filter(query: str, paths: Vec<str>, limit: u64) -> Vec<str>` best first

## lexer.blood (core owner)
- `@derive(Copy, Eq) pub enum SpanKind { Plain, Keyword, Str, Comment, Number, Type, Punct }`
- `@derive(Copy) pub struct Span { start: u64, end: u64, kind: SpanKind }` (byte cols in line)
- `pub fn highlight_line(line: str, ext: str) -> Vec<Span>` — covers whole line, non-overlapping, sorted.
  Languages by ext: blood/rs/go/js/ts/py/c/h/cpp/java/sh/toml/md/json generic fallback.
  Line-local only (block comments/strings across lines are a known v0.1 limit).

## diff.blood (core owner)
- `pub fn unified_diff(old: str, new: str, path: str) -> str` (--- a/path, +++ b/path, @@ hunks, context 3)
- `pub struct PatchResult { ok: bool, text: str, error: str }`
- `pub fn apply_proposed(current: str, proposed: str) -> PatchResult` — v0.1 proposal format is
  full-file replacement; ok=false with error if proposed is empty while current is not (guard).
- `pub fn diff_stats(old: str, new: str) -> (u64, u64)` (added, removed lines)

## paths.blood (core owner)
- `pub fn normalize_path(p: str) -> str` (resolve . and .. lexically, "/" separators, no trailing /)
- `pub fn is_within(root: str, p: str) -> bool` (both normalized; p == root or under root/)
- `pub fn join_rel(root: str, rel: str) -> Option<str>` None if rel escapes root (.., absolute)
- `pub fn ext_of(path: str) -> str` (lowercase, no dot; "" if none)
- `pub fn base_name(path: str) -> str`

## agent_core.blood (agent owner)
- `pub struct AgentConfig { base_url: str, model: str, api_key: str }`
- `pub fn parse_config(text: str) -> AgentConfig` key=value lines (base_url/model/api_key), # comments
- `pub fn config_ready(c: AgentConfig) -> bool` (all non-empty)
- `pub fn build_request(c: AgentConfig, system: str, user: str) -> str` JSON body for
  POST {base_url}/chat/completions (OpenAI-compatible), stream:false. Proper JSON escaping.
- `pub struct AgentReply { ok: bool, content: str, error: str }`
- `pub fn parse_reply(json: str) -> AgentReply` choices[0].message.content; error message extraction
- `pub struct Proposal { has_edit: bool, path: str, new_text: str, has_command: bool, command: str, prose: str }`
- `pub fn parse_proposal(content: str) -> Proposal` — fenced blocks:
  ```vein-edit path=relative/path
  <full new file text>
  ```
  ```vein-run
  <command>
  ```
  Everything outside fences = prose.
- `pub fn system_prompt() -> str` instructs model on the two fence formats + approval model.
- `pub fn user_prompt(path: str, file_text: str, selection: str, ask: str) -> str`

## App shell (app owner) — owns app/*.blood except host.blood/agent_panel.blood
Window, tree, tabs, editor surface, palette, find, status bar, panels layout.
State/Msg in app/main.blood; draw helpers may split into app/view.blood etc.
Host effects ONLY via host.blood functions (agent owner) — app owner defines
the calls it needs and lists them in its report if host.blood isn't ready;
agent owner implements to this contract:

## host.blood (agent owner, namespace vein)
- `pub fn list_dir(root: str, rel: str) -> Vec<vein.core.Entry>` needs Fs (one level; depth set by caller via rel)
- `pub fn read_file(root: str, rel: str) -> Option<str>` needs Fs (guarded; None on error/binary/too big >2MB)
- `pub fn write_file(root: str, rel: str, text: str) -> bool` needs Fs (guarded)
- `pub fn run_command(root: str, cmdline: str) -> (i64, str)` needs Process — shell: sh -c / cmd /C by OS;
  returns (exit code, combined stdout+stderr capped). cwd=root.
- `pub fn git_status(root: str) -> str` needs Process (branch + porcelain; "" if not a repo)
- `pub fn git_diff(root: str, rel: str) -> str` needs Process
- `pub fn load_agent_config() -> vein.core.AgentConfig` needs Env+Fs (env overrides config file)
- `pub fn load_settings_font() -> u64` needs Env+Fs (persisted editor font
  size from the separate `settings` file; 13pt default on any failure)
- `pub fn save_settings_font(pt: u64) -> bool` needs Env+Fs (merge-save the
  clamped size; symlinked settings file/`vein` dir refused; false on failure)
- `pub fn load_settings_theme() -> bool` / `save_settings_theme(light)`,
  `load_settings_line_numbers() -> bool` /
  `save_settings_line_numbers(on)` and
  `load_settings_auto_close() -> bool` /
  `save_settings_auto_close(on)` needs Env+Fs (same settings
  file and merge/symlink rules; dark / line numbers on /
  auto-close on by default)
- core/settings.blood: `EDITOR_FONT_DEFAULT/MIN/MAX` (13/9/24),
  `clamp_editor_font_pt(pt)`, `parse_settings_font(text) -> u64`,
  `render_settings_font(existing, pt) -> str` (merge, preserves other
  lines), `parse_settings_theme` / `render_settings_theme`,
  `parse_settings_line_numbers` / `render_settings_line_numbers`,
  `parse_settings_auto_close` / `render_settings_auto_close`
- `pub fn agent_ask(c: vein.core.AgentConfig, system: str, user: str) -> vein.core.AgentReply`
  needs Process+Fs — system curl; request body and a curl config file carrying the
  Authorization header are written to OS temp files and deleted after the call.
  Stdin config is NOT used (Blood 0.0.23 std.sys.Command cannot feed stdin);
  the key is never in argv and is not logged. HTTPS is enforced
  (http allowed only for 127.0.0.1/localhost local model servers);
  newline/control chars in key/URL/model are rejected (config injection).
