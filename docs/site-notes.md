# Site notes — vein.code showcase

**Vein — the lightweight agentic IDE written in Blood.** Independent
project, not affiliated with Anomaly or other projects named "Vein".
v0.1 is in development, not released — site copy must keep saying so.

## Hosting decision (2026-12-28)

- **Domain purchase skipped for now.** No `veincode.dev` / `vein.codes`
  purchase in this run; revisit when there's a release to point at.
- **Site = GitHub Pages** from the public repo `californiaAlmonds/vein-code`:
  **https://californiaalmonds.github.io/vein-code/**
- `site/index.html` is the showcase page; `.github/workflows/pages.yml`
  deploys it. The page is self-contained (no extra CSS/asset files);
  keep it that way until real assets exist.

## Canonical URL: keep it configurable

- Treat `https://californiaalmonds.github.io/vein-code/` as the current
  canonical URL, but write copy/links so swapping in a custom domain
  later is a one-place change (canonical tag, og:url, README/site
  links). Relative links inside the site; absolute URL only where a
  canonical/OG tag requires it.
- If a domain is bought later: add `site/CNAME` (or the Pages custom
  domain setting), update the canonical/OG URLs, and keep the
  github.io URL working (Pages redirects automatically once the custom
  domain is set).

## What to add once the real UI is verified

Only real evidence — no mockups presented as product, no invented
benchmarks, user counts, testimonials, or download claims.

1. **Real screenshots** of the actual v0.1 window (Linux + macOS),
   captured from a verified build: editor + file tree, command
   palette, agent diff-approval moment. Caption each with OS + build
   state ("v0.1 development build, unsigned").
2. **A short real screen capture** (the Ship or Slop ep2 demo footage
   can double here) — actual typing, save, agent proposal, Apply.
3. **Install/build instructions** linked to CONTRIBUTING.md, with the
   honest prerequisites (Blood 0.0.23 pre-alpha, Clang ≥ 19 + wgpu v29
   on Linux, Xcode CLT ≥ 16.3 on macOS, Windows experimental).
4. **CI status badge** once the first Actions run is green on
   Linux/macOS (Windows badge, if shown, labelled experimental).
5. **Release/download section only when a release exists.** Until
   then: "v0.1 in development — build from source" with the repo link.
   CI artifacts are unsigned/unnotarized development builds, not
   downloads to promote.

## Copy rules

- Tagline verbatim: *Vein — the lightweight agentic IDE written in
  Blood*; brand `vein.code`; independent-project disclaimer on the page.
- Approval-first agent is the differentiator to lead with: "the agent
  proposes, you approve the diff."
- Nothing on the page may imply affiliation with Anomaly, or confuse
  Vein with other Blood-ecosystem projects named Vein (UI framework,
  headless browser, Python-to-Blood language, macOS file manager).
- **Claim accuracy (2026-12-28 QA corrections — these were overclaimed
  and must not come back):**
  - Agent key transport is **not** curl stdin config (`-K -` is
    impossible: Blood 0.0.23 `Command` has no stdin). Body +
    `Authorization` curl config go through OS temp files created
    exclusively (`CreateNew`/`O_EXCL`) with mode `0600`, deleted after
    the call; key never in argv/logs; residual risk = brief temp-file
    existence on disk (owner-only `0600` on POSIX; temp-dir ACLs on
    Windows). HTTPS is enforced (plain HTTP only for
    `127.0.0.1`/`localhost`, exact host boundary, userinfo rejected;
    newlines/control characters rejected in key/URL/model) — verified
    in code and blind re-QA, so the page may state it as done.
  - Commands are **not confined/sandboxed**: cwd = workspace root,
    user's full privileges, whole filesystem reachable. Approval is
    the control. Only Vein's own file writes are workspace-guarded —
    keep that distinction sharp; a bare "workspace confinement"
    heading must say which half it means.
  - No find-in-files feature in the v0.1 shell (`core/search.blood`
    is core-ready, UI pending), no editor clipboard, no dirty-quit
    guard, no streaming; agent/run are synchronous (UI freezes, agent
    up to 120s). Don't imply any of these exist.
  - Version is `0.1.0-dev` until v0.1 actually releases; no bare
    "0.1.0" release implication.
