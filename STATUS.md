# Status

> Started fresh on 2026-12-11. The full v1 log (every chunk's Done entry, the judgment calls of
> every batch, coverage tables, the history back to chunk 0) is kept unchanged in
> `docs/archive/STATUS-v1.md`. Read it only when a line below points there.

## Start here (handoff written 2026-12-11)

**v1 is complete and live** at https://yaksh-patel.github.io/sql-atlas/: **107 problems** (36 Easy
/ 40 Medium / 31 Hard). **Content is paused at 107** (Yaksh, 2026-12-10): don't propose new
problems unless he asks.

**Next: the v1.1 quality pass** (PLAN → *v1.1*, chunks 16–21; planned with Yaksh 2026-12-11).
The order is 16 → 17 → 18 → 19; 20 (faster CI) and 21 (UI) fit in any slot.

**Chunk 16 is done** (Yaksh approved the rule 2026-12-11: length targets as drafted, **a worked
example in every statement**). It now lives in CONTENT.md §2, rules 2 and 7.

**Next session: run chunks 17, 20 and 21a in parallel** (PLAN → *v1.1*; Yaksh asked for this
2026-12-11). Who owns which files is set out at the top of PLAN's v1.1 section; keep to it.
- **17:** Opus 5.5 writers rewrite every statement and its hints to CONTENT §2. There are four
  blocks of about 27 problems, run in two waves of two. Each writer lists every rule it reworded
  or moved into the sample.
- **20:** one Opus 5.5 agent makes CI faster. It is the only agent that builds the site or runs
  Playwright.
- **21a:** one Fable 5.2 agent writes a UI critique from screenshots of the live site to
  `docs/brainstorming/ui-critique.md`.
  **Spawn it with the Agent tool's `model: "fable"`.** Leaving it out runs the agent on the
  main chat's model (Opus 5.5). Use the general-purpose agent, not the PayZen
  "readonly … fable-5" agent, which is pinned to the older Fable 5 and can only read files.
  Ask it to state its model ID at the top of its report, to confirm it ran on Fable 5.2.

When they finish, merge, then run the full build, unit and Chrome e2e myself, commit, and push
(that makes 3+ chunks). Then 18 (Fable review), 19, and 21b once Yaksh picks from the critique.

**Models** (Yaksh, 2026-12-11): Opus 5.5 by default. **Fable 5.2** for chunk 18 (hostile review),
chunk 19's wrong answers, and chunk 21's design critique. Run one or two Fable agents at a time.

**Phase 2** (custom domain, sign-in) is parked: it lives in `docs/PLAN-2.md`. Don't propose it
until Yaksh raises it.

**Pushes are batched** (Yaksh, 2026-12-10: every push runs a 25–40 min Actions run): commit each
chunk locally, push every 2–3 chunks, and check the run once it's done. **Unpushed:**
- `ae11273` (STATUS: 10h live, CI green);
- the 2026-12-11 restructure commit (this STATUS, the archive, PLAN-2, chunks 16–21, the style
  draft).

## Waiting on Yaksh (at his pace; details in `docs/archive/STATUS-v1.md`)

- **Chunk 21a, when it lands:** pick which UI items to build in 21b.
- **Content reviews** while he solves problems. For each batch, the judgment calls are under its
  heading in the archive: *Batch 10h*, *10g*, *10f*, *10e*, *10d*, and *Batch 10a/10b/10c* for
  the launch set (chunk 12c). Apply his lists whenever he brings them.
- **Questions from built chunks** (each is in that chunk's Done entry in the archive):
  - 12j: what counts as an active day, and the shades;
  - 12i: where the star sits, and whether notes belong in transfer links;
  - 12h: a skim of the error-helper wording;
  - 12g: his final look at home and the plan tiles;
  - 12f: a try of the editor settings;
  - 12b: a look at the custom-test UX;
  - the study plans on the live site.

## Lessons that still apply (carried over from the archive)

- **CI checks:**
  - A red CI never deploys, so check the run's result before calling anything live.
  - Read a run without `gh` (it is signed in to the office account: never use it here):
    `api.github.com/repos/Yaksh-Patel/sql-atlas/actions/runs` → jobs → check-run `annotations`.
    Full logs need sign-in, and unauthenticated API calls are limited to 60 an hour, so poll
    sparingly.
- **CI runs on Linux:**
  - Tests must not assume Mac key labels; check `navigator.platform` as `pages.spec.ts` does.
  - Axe checks the Linux shortcut label ("Ctrl+Shift+Enter"), not the Mac symbols.
  - Re-builds inside tests pass `maxQueryMs: Infinity`; the real 1 s gate runs once, in
    *Compile problems*.
  - Reproduce CI-only flakes with `CI=1 … --workers 12`.
  - GitHub shows at most 10 error annotations per step.
  - 12h's first run failed in *Compile problems* (run 48490788589) and the rerun passed. If it
    happens again, it isn't a one-off: ask Yaksh for the log.
- **This sandbox:**
  - Run Playwright with `--trace off --output <scratchpad dir>` (trace files hit EPERM).
  - `vite build` sometimes fails with EPERM copying into `build/`; a rerun works.
  - Preview locally with `BASE_PATH=/sql-atlas npx vite preview --port 4173`.
- **Content:**
  - Each compiled test must stay under 512 KB (the custom-test limit; a unit test catches it).
  - The reference and every alt must stay well under 1 s per test; aim for about 40 ms.
  - Writers work in scratch folders (`_w<chunk>-<name>/`, built with `--problems`), each
    editing only its own domain files, and never touch git.
  - Seven Opus writers at once hit the 5-hour spend limit (10h). If a limit hits mid-chunk,
    leave STATUS ready to continue and resume the same agents after the reset.

## Done on 2026-12-11

- **Planning and tidying** (no site change):
  - Planned the v1.1 quality pass with Yaksh (chunks 16–21 in PLAN) and the model for each chunk.
  - Drafted the statement style rule. Measured first: median statement 239 / 304 / 354 words
    (Easy / Medium / Hard), and 106 of 107 statements had SQL in them.
  - Moved the old STATUS, unchanged, to `docs/archive/STATUS-v1.md` (its history stays under
    `git log -- STATUS.md`) and Phase 2 to
    `docs/PLAN-2.md`.
  - Pointed PLAN and the checklist at the archive for judgment calls.
- **Chunk 16, statement style rule**: approved by Yaksh (worked example in every statement);
  moved into CONTENT.md §2 (rules 2 and 7); the draft file now records the decision. Planned
  the parallel trio for next session (17 + 20 + 21a) and who owns which files.
