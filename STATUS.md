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

**Done 2026-12-11, in parallel: chunks 16, 17, 20 and 21a** (Done entries below).

**Chunk 18 review done 2026-12-11; waiting on Yaksh's picks.** Read
`docs/brainstorming/chunk18/findings.md` (merged, grouped 1–5 with a recommendation each); the
detail and ready-made test rows and traps are in `review-a.md` (0001–0054) and `review-b.md`
(0055–0107), both run on `claude-fable-5-2`. No correct answer is rejected anywhere; about 25
confirmed holes where a wrong answer passes (10 problems never test the year). Apply only what he
approves, as hidden tests, traps and wording. Then full build, unit, Chrome e2e.
Scratch copies `_w18-a/` and `_w18-b/` (repo root, **untracked: never commit**) hold the probes
and the proposed tests already applied: copy from there, then delete both folders.
`_w18-b/tools` is a symlink to `tools/` (generated tests import `../../../tools/lib/rng`, so a
scratch folder must sit at the same depth as `problems/`, or link `tools`).

**Chunk 18 brief (kept for reference): the Fable 5.2 hostile review** of the rewritten statements (PLAN → Chunk 18).
Feed it the four logs in `docs/brainstorming/chunk17/` (block-a … block-d): each lists, per
problem, every rule kept, reworded or moved into the worked example, plus a "For the reviewer"
list. **Spawn the reviewer with the Agent tool's `model: "fable"`** (general-purpose agent, not
the PayZen "readonly … fable-5" one); without it, it runs on the chat's Opus 5.5. Ask it to state
its model ID first in its report. The main chat stays on Opus 5.5. Then 19 (trap hunting), and 21b once Yaksh picks items from `docs/brainstorming/ui-critique.md`.

**First real CI run of the new workflow: green and deployed** (run 48777727259, 8 min end to
end vs 22–37 before). Jobs: build 99 s, unit 69 s, e2e shards 83–362 s (shards 7–8 are tiny,
4–6 the slowest: rebalancing could save ~2 min if ever worth it), deploy 9 s.

**Small `src/` fixes queued for 21b** (found this session, not yet fixed):
- Submissions list prints raw runtimes (`13.200000286102295 ms`): round `s.ms` at
  `src/routes/problems/[slug]/+page.svelte` ~line 1114.
- Hints render as plain text, so backticks show literally (`{h}` in the same file, hints tab).
  Render inline code (and the last hint's SQL) properly.
- Grader: with 2+ float columns in an unordered result, near-equal floats can pair wrongly
  (`compare.ts`; no current problem hits it). Pinned by an `it.fails` in `compare.test.ts`:
  flip it to `it` when fixed.
- Engine chip stuck at "Loading PostgreSQL N%" if one of the three engine files fails
  (`downloadAssets` in `client.svelte.ts`). Pinned by a `test.fail()` in `e2e/engine.spec.ts`.

**For chunk 18/19 from the writers' logs** (highlights; full lists in the logs):
- 0081: two alts agree with the reference only because no test has a 0.00 purchase: add one.
- 0097: unrounded fractions; one alt returns numeric where the reference returns float8 and
  both pass. Decide whether to ask for rounding.
- 0003 (and 0037, 0060 once each) tripped the 1 s gate under load from parallel agents; fine
  alone, but 0003's `alt/self-join-ends.sql` is near the edge (1074 ms once).
- 0071, 0080: explanations still quote the old worked examples (still correct).
- 0094's worked example differs from the approved draft (it reused a sample answer; now
  invented numbers). Revert if Yaksh wants the approved text exactly.
- Length: every block's medians are still over target (Easy ~170–215, Medium ~240–265, Hard
  ~240–350) because no tested rule was dropped. 0107 (427), 0061 (384), 0084 (391), 0086 (383)
  are the longest.

**Models** (Yaksh, 2026-12-11): Opus 5.5 by default. **Fable 5.2** for chunk 18 (hostile review),
chunk 19's wrong answers, and chunk 21's design critique. Run one or two Fable agents at a time.

**Phase 2** (custom domain, sign-in) is parked: it lives in `docs/PLAN-2.md`. Don't propose it
until Yaksh raises it.

**Pushes are batched** (Yaksh, 2026-12-10: every push runs a 25–40 min Actions run): commit each
chunk locally, push every 2–3 chunks, and check the run once it's done. **Pushed 2026-12-11** with chunks 17, 20 and 21a (CI green, live). **Unpushed:** the STATUS commit
  recording that run.

## Waiting on Yaksh (at his pace; details in `docs/archive/STATUS-v1.md`)

- **Chunk 21a landed:** pick which UI items to build in 21b from `docs/brainstorming/ui-critique.md`
  (top: results pane too small after Submit, verdict header too tall, 158 px of chrome above the
  workspace, flat panes in dark, Accepted under-celebrated; 10 S-effort quick wins).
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
- **Chunks 17, 20, 21a, run in parallel** (two waves of two Opus writers, one Opus CI agent, one
  Fable 5.2 critic; ~1 h wall time, no spend limit hit):
  - **17:** all 107 statements and hints rewritten (only the body and `hints`; front matter
    otherwise byte-identical, checked across all 107). No SQL left in any statement; every
    statement has a worked example and an order sentence matching `ordered`.
  - **20:** CI split into `build` → `unit` + 8 e2e shards → `deploy`; measured from 4 real
    runs, e2e was ~92% of the time (1236–1900 s). New `--traps-json` build flag; new
    `e2e/engine.spec.ts`; more transfer-link and grader tests; two `src/` bugs pinned as
    expected failures (above). ARCHITECTURE §8 updated.
  - **21a:** `docs/brainstorming/ui-critique.md`, confirmed run on `claude-fable-5-2`;
    screenshots were in the session scratchpad (not kept).
  - Integrated check: build:problems 107/0 errors, unit 593 + 1 expected fail, check clean,
    Chrome e2e 448 passed (5.5 min).
