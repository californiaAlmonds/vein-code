# Ship or Slop — Vein build-in-public arc (3 episodes)

> Superseded premise (2026-12-31): Vein is at 0.2.0-dev development
> prerelease with unsigned executables on GitHub. References below to
> "v0.1 in development, not released" are the original plan's wording;
> verify current state in STATUS.md before scripting any episode.


Channel: **Ship or Slop** (@ShipOrSlopAI, "Signal over hype").
Subject: **Vein — the lightweight agentic IDE written in Blood**
(brand vein.code), an independent project, not affiliated with Anomaly
or other projects named "Vein". Blood is pre-alpha 0.0.23; Vein v0.1 is
in development, not released. No episode uploads until v0.1 is verified
and blind QA passes (see gates below).

## Channel rules (apply to all 3 episodes)

- **Real evidence on screen.** Real screenshots, real terminal output,
  real screen capture of the actual build. No fake UI, no mockups
  presented as product, no stock "code" footage standing in for Vein.
  Annotation/shapes go *on top of* real material, never instead of it.
- **Hook must not rest on an already-obvious fact/disclaimer.**
  "Blood is pre-alpha" is context, not the hook. The hook is a concrete
  tension or discovery (see ep1).
- **Natural either/or ending.** Narration asks two natural either/or
  questions; **SHIP (lime) / SLOP (violet) stamps appear on screen**
  next to each option. Narration must NOT say "Ship: … Slop: … Pick
  one" or any hard spoken push.
- **Honest AI disclosure** in the description (AI-assisted production /
  TTS narration as applicable) and truthful answers to YouTube's upload
  questions. No burned-in label required for this format.
- **Blind QA before publish:** reviewers who only see the cut check
  frame-by-frame that the subject the narration names is visible in
  each beat, text is readable at phone size, no dead/static stretches,
  audio loudness normalized (~−14 LUFS), TTS pace natural, numbers
  pronounced correctly ("zero point zero twenty-three" for 0.0.23 —
  verify TTS says it that way, fix script spelling if not).
- **No secrets on screen:** no API keys, tokens, private paths or
  personal notifications in captures. Agent episodes use a throwaway
  workspace and a key that never appears in frame/argv/logs.
- Fireship-style titles: short, concrete, a little confrontational —
  but every claim in the title must be true in the video.

## Episode 1 — Why build an IDE in a pre-alpha language?

**Angle:** Not "look, a new language" (obvious) — the discovery that
shaped the whole project: Blood's own editor widget can't tell your app
what the user typed, so the IDE had to own its buffer from line one.
That's the real first boss fight of building on pre-alpha, and it's
evidence we actually have (verified 2026-12-28, docs/architecture.md).

**Title options (Fireship-style):**

1. `The editor widget couldn't read my own text`
2. `Building an IDE in a language at version 0.0.23`
3. `Blood's editor forgot what I typed, so I wrote my own`

Recommended: **1** (concrete tension, true, no disclaimer-hook).
Thumbnail/first frame: real `editor.blood` source with `doc` private
highlighted + "can't read this" annotation.

**Hook (first 3 seconds):** "The editor widget couldn't tell me what I
typed. So my IDE had to write its own editor — before it could save a
single file."

### Ep1 full script (ready to produce once v0.1 verified; ~55–60s)

Narration (TTS, fast and natural; ~150 words):

> The editor widget couldn't tell me what I typed. So my IDE had to
> write its own editor — before it could save a single file.
>
> I'm building Vein, a lightweight agentic IDE, in Blood — a language
> at version zero point zero twenty-three. Pre-alpha. The UI toolkit
> even ships a multiline editor widget. Perfect, right?
>
> Except the document inside it is private. No text getter. No
> revision counter. You can type into it… and your app can never read
> it back. An IDE that can't read its own buffer can't save, can't
> search, can't show the agent your code.
>
> So Vein owns the buffer itself: lines, caret, selection, undo — and
> renders every visible line by hand, syntax colours and all. More
> work. But now saving is mine, diffs are mine, and when the agent
> proposes an edit, you approve the diff before anything touches disk.
>
> That's the deal with pre-alpha: the missing piece becomes your
> architecture.
>
> So — is building on a language this young how you get in early?
> [SHIP stamp on screen]
> Or is it just volunteering to write the toolkit yourself?
> [SLOP stamp on screen]

Ending note: narration asks the two questions only; SHIP (lime) /
SLOP (violet) stamps land on screen beside each option. No spoken
"Ship/Slop/Pick one".

### Ep1 shot list (all real evidence)

| # | Beat | Visual (real) | Notes |
|---|---|---|---|
| 1 | Hook | Screen capture: typing into a minimal `v.editor` counter-style test app (real Blood `ui` window), then cut to the app failing to print/save the text | Must be a real run; if the failure demo can't be shown cleanly, use the source evidence in shot 2 as the opener instead — do not fake a dialog |
| 2 | "document is private" | Real screenshot of `pkg/ui/editor.blood`: `SharedDocument` with private `doc`, public methods `new/mount/session/position/pane_live` only; zoom-crop to those exact lines, highlight `doc` | Evidence card fills frame; body text readable at phone size |
| 3 | Version context | Real terminal: `blood --help` / toolchain path showing `blood-0.0.23`, plus `workspace.blood` with `toolchain: "0.0.23"` | Establishes 0.0.23 without making it the hook |
| 4 | "owns the buffer" | Real Vein v0.1 window (once verified): typing, caret/selection, syntax colours, save, dirty indicator clearing | Only after v0.1 verification; no mockup UI |
| 5 | Agent approval tease | Real agent panel: proposed edit as diff, cursor hovering Apply (don't apply — that's ep3) | No API key anywhere in frame |
| 6 | Ending | Split frame: Vein window left / `editor.blood` source right; SHIP (lime) stamp by first question, SLOP (violet) by second | Stamps on screen only |

Description draft (ep1): one line on Vein + independent-project
disclaimer + "Blood 0.0.23 is pre-alpha; Vein v0.1 in development, not
released" + repo/site link (https://californiaalmonds.github.io/vein-code/)
+ honest AI disclosure (script/TTS/editing assistance as applicable).

## Episode 2 — v0.1 demo (real screen capture)

**Angle:** The whole loop in under a minute, no cuts that hide loading:
open a real project folder → fuzzy-open a file → edit with syntax
highlighting → find → save → run a command in the run panel → git
status. Speed is the claim, so show a real clock/timer overlay from
the capture itself, not an invented benchmark.

**Title options:**

1. `An IDE in Blood just opened my project`
2. `v0.1 of my pre-alpha IDE, no cuts`
3. `It edits, saves, and runs — in version 0.0.23`

**Hook:** "No cuts. This is the whole IDE, built on a pre-alpha
language, opening a real project."

**Ending (natural either/or + on-screen stamps):** "Is this already
enough IDE for real work?" [SHIP] "Or is it a demo that dies on the
first big repo?" [SLOP] — only use if the capture honestly supports
the question (show the repo size/file count on screen).

**Evidence:** single continuous real capture (speed-ramp only if
labelled on screen), real repo, `blood check` / `blood test core/`
output as a closing card. State OS + unsigned development build in
description. Blind QA checks every named feature is visible when
named.

## Episode 3 — Agent proposes, human approves

**Angle:** The differentiator: BYOK agent gets the current file,
proposes an edit, Vein renders the diff, nothing touches disk until
Apply; then an agent-proposed command shown verbatim, approved, run
in the workspace. Also show a Reject — approval-first means "no" is a
real button.

**Title options:**

1. `My AI agent can't touch my files without asking`
2. `The agent proposes. I approve the diff.`
3. `Agentic IDE, but the agent has no write access`

**Hook:** "The agent wrote the fix. It still can't save it. Watch."

**Ending (natural either/or + on-screen stamps):** "Is approve-the-diff
the right default for agentic coding?" [SHIP] "Or does the friction
kill the whole point?" [SLOP]

**Evidence:** real agent round-trip (busy indicator visible — v0.1 is
request/response via curl, no streaming; don't fake token streaming),
real diff preview, Apply → file changes on disk (show `git diff`
after), Reject path on a second proposal, command approval verbatim.
Key never on screen; throwaway workspace; model/endpoint named in
description if shown. Honest AI disclosure covers both the in-video
agent and production assistance.

## Production gates (all episodes)

1. v0.1 verified on the OS being captured (ep1 shots 4–5, ep2, ep3).
2. Blind QA pass (frame-by-frame subject check, readability, loudness,
   TTS numbers/pace) — recursively fix until QA passes.
3. Secrets sweep of every frame (keys, tokens, notifications, paths).
4. Description: honest AI disclosure, pre-alpha/not-released note,
   independent-project disclaimer, repo/site link.
5. Episodes publish only after the gates above pass for that episode;
   this plan alone is not a publish decision.
