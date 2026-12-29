# Vein — project status

Updated: 2026-12-30. Version: **0.1.0-dev** (unreleased).

Vein (brand **vein.code**) is a lightweight agentic IDE being built in
[Blood](https://github.com/anomalyco/blood) 0.0.23 — native window, no
Electron, bring-your-own-key agent with approval-first edits. It is an
independent project, not affiliated with Anomaly or with other projects
named "Vein" in the Blood ecosystem.

- Repo: https://github.com/californiaAlmonds/vein-code
- Site: https://californiaalmonds.github.io/vein-code/
- `main` is branch-protected; changes land via feature branch + PR.

## Current state

The core, native shell and the first post-v0.1 features (find-in-files,
run deadline, dirty-quit guard) are merged on `main`. This is still a
development build, **not a release**: no binaries are published, and the
documented security residuals below remain blocking for any release or
security claim.

What exists:

- **Core logic** (`core/`, pure, no host capabilities): buffer with
  undo, file-tree model, syntax lexer, diff/patch, path-traversal
  guard, fuzzy match, workspace search core, agent proposal parsing.
- **Native shell** (`app/`): window, file tree, tabs, editor surface
  (Vein owns its buffer — Blood 0.0.23's editor widget cannot expose
  edited text to the app), command palette, find-in-file, agent panel,
  run panel, git panel.
- **Agent layer:** OpenAI-compatible BYOK endpoint from env/local
  config outside the repo; current file (+ selection) as context;
  proposed edits render as a diff and are written only on Apply;
  proposed commands are shown verbatim and run only on Approve.
- **CI:** GitHub Actions matrix for Linux, macOS (Apple Silicon), and
  Windows (experimental upstream, continue-on-error), installing Blood
  0.0.23 from official release assets. **Green on all three OSes**
  (check + core/app tests + release build per OS); the Windows result is
  proven less strongly because that job cannot fail the workflow.
- **Screenshots:** real dev-build captures (welcome, editor find, agent
  panel) in `assets/` and `site/assets/`, taken on Linux with software
  Vulkan (lavapipe) under Xvfb. No macOS/Windows capture yet.

## Verified

- `blood check` passes.
- **153 tests pass** (91 core + 62 app), headless.
- Linux release build produced locally: **2.2 MB** binary,
  `--version` reports `0.1.0-dev`.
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
- The latest re-review passed with no new bypass found; one
  non-blocking residual was noted (the path-search budget bounds
  listing count, not entries per listing).

## Known limits (0.1.0-dev)

- Find-in-files UI is wired (Ctrl/Cmd+Shift+F; bounded walk, dirty
  buffers searched, case/whole-word toggles, click a hit to jump) —
  landed, listed here only because older docs called it missing.
- No editor clipboard (text fields only): upstream `ui` exposes the
  clipboard only via a `Window` handle the `ui.run` callbacks never
  receive, and `ui.Effect` has no clipboard variant.
- Dirty-quit guard covers Ctrl/Cmd+Q and palette Quit (save-all /
  discard / keep editing); the window close button still cannot be
  vetoed — `ui.run` has no close-request hook upstream.
- Run panel renders the last 400 output lines (newest in view);
  there is no true scroll-to-end or command-history recall yet.
- Agent and run panel are synchronous: the UI freezes during a call
  (agent up to the 120s curl timeout; run/approved commands are
  killed at a 60s deadline, git at 30s). No streaming, no mid-run
  cancel button yet.
- Windows support is experimental upstream in Blood; v0.1 builds will
  be unsigned/unnotarized.

## Security residuals

Real gaps, stated plainly (full detail in
[docs/architecture.md](docs/architecture.md)). Acceptable for the
current unreleased 0.1.0-dev state; **blocking for any release or
security-hardened claim**:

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
   release claim.
2. Editor clipboard and window-close veto (both wait on upstream
   `ui` surface); async agent/run with mid-run cancellation.
3. Signed/notarized builds and a first release once the above hold.
