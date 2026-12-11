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

**Chunk 19: hunt done, fixes wait on Yaksh (2026-12-12).** Script `npm run hunt:traps`
(`tools/hunt-traps.ts`, CONTENT §4) and the brief (`docs/brainstorming/chunk19/brief.md`). Eight
Fable 5.2 hunters (A–H, ~13 problems each, two at a time; G and H hit the 5-hour spend limit and
were resumed) tried 1,749 wrong answers: 426 passed, **111 real holes** (1 High). Merged list:
**`docs/brainstorming/chunk19/findings.md`**; detail and verified test rows in `hunt-A.md` …
`hunt-H.md`. **Next:** Yaksh approves groups 1–4 there; then Opus writers apply them (new test
files + the candidate as a trap, as in chunk 18; the candidate SQL is in the block reports, and the
gitignored `_hunt/` folder still has every candidate on this Mac). Then full checks, push, and
chunk 21b once he picks from `ui-critique.md`.

**Chunk 18 done 2026-12-11** (Done entry below). *(Original brief for 19, kept for reference:)* **Chunk 19, trap hunting** (PLAN →
Chunk 19): Opus writes the `tools/` script, **Fable 5.2** writes the candidate wrong answers
(spawn with the Agent tool's `model: "fable"`, general-purpose agent, and ask it to state its
model ID first). Seed it with group 5 of `docs/brainstorming/chunk18/findings.md` (the Lows
Yaksh skipped: far-fetched wrong answers that already pass, ready-made in `review-a.md` /
`review-b.md`), and tell it what chunk 18 already closed so it doesn't repeat them. Then 21b once
Yaksh picks items from `docs/brainstorming/ui-critique.md`.

**Scratch copies for probing a problem**: a repo-root folder at the same depth as `problems/`
(`_wNN-x/` with `problems/_domains` and `_taxonomy.yaml` copied in; generated tests import
`../../../tools/lib/rng`). A probe in `traps/` that "passes every test" is a confirmed hole; a
probe in `alt/` that fails is a confirmed rejection. Never commit these folders.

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

**Left over from chunk 17's logs:** statement length. Every block's medians are still over
target (Easy ~170–215, Medium ~240–265, Hard ~240–350) because no tested rule was dropped. 0107
(427), 0061 (384), 0084 (391), 0086 (383) are the longest. 0094's worked example differs from the
approved draft (new invented numbers, checked correct in 18); revert only if Yaksh asks.

**Models** (Yaksh, 2026-12-11): Opus 5.5 by default. **Fable 5.2** for chunk 18 (hostile review),
chunk 19's wrong answers, and chunk 21's design critique. Run one or two Fable agents at a time.

**Phase 2** (custom domain, sign-in) is parked: it lives in `docs/PLAN-2.md`. Don't propose it
until Yaksh raises it.

**Pushes are batched** (Yaksh, 2026-12-10: every push runs a 25–40 min Actions run): commit each
chunk locally, push every 2–3 chunks, and check the run once it's done. **Pushed 2026-12-11** with chunks 17, 20 and 21a (CI green, live),
and again with chunk 18 (review + fixes): check that run's result at the next turn.

## Waiting on Yaksh (at his pace; details in `docs/archive/STATUS-v1.md`)

- **0013 blank emails (from 18):** the reference treats an empty or all-spaces email as a real
  email, so blank records at a clinic would merge into one patient. The statement now says emails
  are never blank, so it never shows. Ask whether to define "blank counts as no email" instead
  (reference, alts and hints would change).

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

- **Chunk 18, hostile review and fixes** (two Fable 5.2 reviewers, confirmed `claude-fable-5-2`;
  two Opus writers applied; ~1 h):
  - Findings: `docs/brainstorming/chunk18/findings.md` (merged), `review-a.md`, `review-b.md`.
    No correct answer was rejected anywhere. About 25 confirmed holes where a wrong answer
    passed. Yaksh approved groups 1–4 as recommended and skipped group 5 (Lows, now chunk 19
    seeds).
  - Applied in 30 problems (logs: `applied-a.md`, `applied-b.md`): new hidden tests or rows and
    a trap per hole (10 problems never tested the year; same-moment and midnight edges in 0019,
    0028, 0044, 0086; rounding-too-early in 0015, 0023, 0024, 0062, 0067; untested filters in
    0058, 0082, 0084, 0098, 0100). Wording: 0013, 0021, 0022, 0035, 0059, 0081. 0003's slow
    `alt/self-join-ends.sql` dropped. Explanations: 0066 (keep the final sort), 0071, 0080.
  - Expected outputs changed only where approved: 0062 test 09 (+2 rows), 0086 tests 04 and 08.
  - Leads closed with no change: 0097 (no rounding rule needed), 0094 (example correct), 0060
    (gate didn't trip again).
  - Checks: build:problems 107/0 errors/0 warnings, unit 593 + 1 expected fail, check clean,
    full build, Chrome e2e 448 passed (8.1 min).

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
