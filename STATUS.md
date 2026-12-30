# Status

> **Progress page, 2026-12-30** (Yaksh's request): Show more in Recent submissions, and calendar
> days that list their submissions. View only; the 20-per-problem cap stays (his call).

> **"Has a note" filter added 2026-12-29** (Yaksh's request): in the Status filter under Bookmarked,
> `?status=noted`, narrows like Bookmarked. View only: storage, export and import are unchanged.

> **0122 added 2026-12-25** at Yaksh's request (Medium, e-commerce: repeat buys as a top three with
> "+ N more"), so **122 problems** (38 Easy / 52 Medium / 32 Hard). In the Interview warm-up plan (28).
> Original scenario for a general technique. Content is paused again.

> **v1.2 is done (2026-12-22):** nine new problems, 0113–0121, so **121 problems** (38 Easy / 51
> Medium / 32 Hard). See `STATUS-v1.2.md`. Content is paused again.

> Started fresh on 2026-12-11. The full v1 log (every chunk's Done entry, the judgment calls of
> every batch, coverage tables, the history back to chunk 0) is kept unchanged in
> `docs/archive/STATUS-v1.md`. Read it only when a line below points there.

## Start here (handoff written 2026-12-11)

**v1 is complete and live** at https://yaksh-patel.github.io/sql-atlas/: **112 problems** (36 Easy
/ 45 Medium / 31 Hard). **Content is paused** (Yaksh, 2026-12-10): don't propose new problems
unless he asks. 0108–0109 (2026-12-13) and 0110–0112 (2026-12-14) were added at his request.

**Next: the v1.1 quality pass** (PLAN → *v1.1*, chunks 16–21; planned with Yaksh 2026-12-11).
The order is 16 → 17 → 18 → 19; 20 (faster CI) and 21 (UI) fit in any slot.

**Done 2026-12-11, in parallel: chunks 16, 17, 20 and 21a** (Done entries below).

**Chunks 19, 21b (quick wins) and 21c (five larger UI items) done 2026-12-12** (Done entries
below). **Next:** nothing is queued. Open when Yaksh wants them: the rest of
`docs/brainstorming/ui-critique.md` (#3 merge the site header into the workspace bar, a11y risk
medium; #10 home tile weights; #12–14; #6/#7/#9 done 2026-12-14),
17 statements still >35% over target, and a timeout for `hunt:traps`.
`docs/brainstorming/gemini-sandbox-critique.md` (Fable, 2026-12-13): **declined** by Yaksh the
same day ("all look okay with our site"). Don't raise its ideas again.

**Scratch copies for probing a problem**: a repo-root folder at the same depth as `problems/`
(`_wNN-x/` with `problems/_domains` and `_taxonomy.yaml` copied in; generated tests import
`../../../tools/lib/rng`). A probe in `traps/` that "passes every test" is a confirmed hole; a
probe in `alt/` that fails is a confirmed rejection. Never commit these folders.

**First real CI run of the new workflow: green and deployed** (run 48777727259, 8 min end to
end vs 22–37 before). Jobs: build 99 s, unit 69 s, e2e shards 83–362 s (shards 7–8 are tiny,
4–6 the slowest: rebalancing could save ~2 min if ever worth it), deploy 9 s.

**Left over from chunk 17's logs:** statement length. Every block's medians are still over
target (Easy ~170–215, Medium ~240–265, Hard ~240–350) because no tested rule was dropped. 0107
(427), 0061 (384), 0084 (391), 0086 (383) are the longest. 0094's worked example differs from the
approved draft (new invented numbers, checked correct in 18); revert only if Yaksh asks.

**Models** (Yaksh, 2026-12-11): Opus 5.5 by default. **Fable 5.2** for chunk 18 (hostile review),
chunk 19's wrong answers, and chunk 21's design critique. Run one or two Fable agents at a time.

**Phase 2** (custom domain, sign-in) is parked: it lives in `docs/PLAN-2.md`. Don't propose it
until Yaksh raises it.

**Pushes are batched** (Yaksh, 2026-12-10: every push runs a 25–40 min Actions run): commit each
chunk locally, push every 2–3 chunks, and check the run once it's done. **Pushed 2026-12-12** with chunk 19 and the bug/CI work: run
48934318012 green and live, 6 min end to end (was 8); e2e runners now 207–276 s (were 83–362 s).

## Waiting on Yaksh (at his pace; details in `docs/archive/STATUS-v1.md`)

- **21b, the rest of the UI critique:** he asked for the quick wins first (2026-12-12; being built).
  The larger ranked items in `docs/brainstorming/ui-critique.md` wait for his next pick.
- **Content reviews** while he solves problems (judgment calls per batch are in the archive:
  *Batch 10h*, *10g*, *10f*, *10e*, *10d*, *Batch 10a/10b/10c*). Apply his lists when he brings them.
- **Built features (12b–12j, study plans, shipped fixes):** he looks at them on the live site in his
  own time and reports bugs (2026-12-12). Treat them as accepted; don't list or raise them.

## Lessons that still apply (carried over from the archive)

- **CI checks:**
  - A red CI never deploys, so check the run's result before calling anything live.
  - Read a run without `gh` (never use it here):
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

## Done on 2026-12-14

- **0110–0112 added** (Yaksh asked, after an overlap check of seven interview-style problems he
  pasted: four repeated 0002, 0020/0084, 0108 and 0106 and were skipped). Three Opus writers in
  parallel, each with its own `hunt:traps` run; all Medium.
  - **0110 top-three-suppliers-per-category** (e-commerce): strict ROW_NUMBER top three, ties by
    units then id; the ties-broken twin of 0002. 9 tests, 18 traps, 2 alts. New "Suppliers"
    section in `e-commerce.md`. Trap `no-id-tie-break` is caught only by test 09, where the
    planner hash-aggregates; a PGlite upgrade that changes the plan would fail the build loudly.
  - **0111 highest-and-lowest-month-per-currency** (finance): two picks per group in one row,
    earliest day on ties both ways, `Mon-YYYY` labels. 8 tests, 12 traps, 2 alts, hunt 19/19
    caught. New "Exchange rates" section (`fx_rates`) in `finance.md`.
  - **0112 patients-always-back-within-30-days** (healthcare): LAG + "every gap ≤ 30" in HAVING;
    one-visit patients excluded. 10 tests, 12 traps, 2 alts; no domain change.
  - Plans: 0110 and 0111 in window-functions › Ranking; 0112 in window-functions › Looking back
    and dates-and-time (blurb now twenty-four).
- **UI critique #6, #7, #9** (one Opus agent; log `docs/brainstorming/ui-21d-wide-pages.md`):
  Progress and plan pages on `--wide` (shared left edge with Home/Problems; only About and 404
  keep the reading column); Progress as a 5/12 + 7/12 grid with a "Your data" section (3,221 →
  1,895 px at 1440); plan detail with a step rail, side summary card and "n / m" section counts.
  Open nits in the log (small calendar at 1024, Progress h1 2.5 rem vs 2 rem).
- `e2e/submit.spec.ts` compact-header test now waits for the verdict animation to settle (it
  failed about 1 run in 3 locally).
- Checks: build:problems 112/0/0, check clean, unit 625, site build, e2e 479 passed (5.0 min).

## Done on 2026-12-13

- **Atlas series footer** (Yaksh asked): `AtlasSeries.svelte` in the footer links ML Atlas and Case
  Atlas, marks SQL Atlas as "You are here" and links the personal site's /resources/. The same block
  is in Case Atlas's footer and ML Atlas's home page: change all three together. e2e: pages.spec
  "the footer links the other two Atlases" (durations.json updated).
- **0108 and 0109 added** (Yaksh asked, after comparing problems he had generated on Gemini:
  original takes on two of them, house style; the third duplicated 0018). Two Opus writers in
  `_w108/` and `_w109/`, each with its own `hunt:traps` run.
  - **0108 trailing-seven-day-spend-per-campaign** (Medium, marketing): a `RANGE … INTERVAL '6
    days'` frame over sparse days; 9 tests, 10 traps, 2 alts (self-join, calendar + `ROWS`).
    Hunt hole: missing final `ORDER BY` (uncatchable; the window sort already gives the order).
    New `daily_spend` lines in `marketing.md`. Plans: window-functions (Running totals), dates.
  - **0109 product-funnel-by-category** (Medium, e-commerce): conditional distinct counts per
    category, empty category kept, NULL rate sorted last; 9 tests, 15 traps, 2 alts. Hunt hole:
    no tie-break (uncatchable with ≤5 categories, as `COUNT(DISTINCT)` groups in category
    order). New `product_events` section in `e-commerce.md`. Plan: interview-warm-up.
  - Plan blurbs now say twenty-three (dates) and twenty-six (interview-warm-up).
  - Checks: build:problems 109/0/0, check clean, unit 625, site build, e2e 464 passed (5.1 min).
- **Gemini sandbox design critique** (Fable): `docs/brainstorming/gemini-sandbox-critique.md`.
  Yaksh declined all of it: the workspace stays as is.

## Done on 2026-12-12

- **Chunk 21c, five larger UI items** (Yaksh picked them; two Opus agents in parallel, ~1 h):
  workspace (critique #1, #2, #5, #4: results card grows on a failed Submit or custom test, with a
  maximise toggle, never after the user drags; compact verdict header, diff ~108–130 px below the
  tab bar; Accepted moment with first-solve confetti; panes as cards with gutter splitters) and the
  problem list (#8: table top 386 → 199 px, 5–6 more rows). Logs `ui-21c-workspace.md`,
  `ui-21c-problem-list.md`; DESIGN and PRODUCT updated. Open nits from the list agent: at 1024
  long titles wrap and categories truncate; many filter badges plus a long Sort label wrap the
  toolbar at 1280 (Firefox sooner). Checks: check clean, unit 625, build 107/0/0, e2e 458.
- **Later the same day, in parallel (Opus agents):**
  - **21b quick wins 2–10** (log `docs/brainstorming/ui-21b-quick-wins.md`; DESIGN.md has the new
    motion, depth, hover, tab-strip, reveal and empty-state rules). Screenshots were in the
    session scratchpad (not kept). Note: restart `vite preview` after every `build:site`.
  - **Data audit** of all test data against the domain files (`data-audit.md`): 22 clashes; Yaksh
    said go: 9 row fixes (no expected output changed, 931 compared) and 13 domain rules loosened
    (`data-audit-applied.md`). **0013:** a blank or all-spaces email now counts as no email
    (statement, reference, alts, hints, explanation, test 09, two traps).
  - **12 longest statements trimmed** (`statement-trims.md`, he said "do what is best"); none
    reached target without losing a tested rule; 17 more are still >35% over.
  - **0055 hint:** a lone keyword inside a prose sentence stays prose (`hints.ts`); e2e timings
    re-recorded CI-style (ARCHITECTURE §8 now says to set `E2E_TRAPS_JSON`).
  - Stopped an old ML Atlas local preview server (`serve.mjs`, port 8731) left from 2026-12-05.

- **Chunk 19, trap hunting** (8 Fable 5.2 hunters, then 2 Opus writers; one Opus agent on bugs
  and CI in parallel):
  - New `npm run hunt:traps` (`tools/hunt-traps.ts`; CONTENT §4): runs candidate wrong answers
    from the gitignored `_hunt/<NNNN-slug>/` against the hidden tests, as loaded and with rows
    reversed. It can't stop a runaway query (one hung a hunter's run).
  - 1,749 candidates, 426 passed, 111 real holes (1 High: 0027 dropped a depot with nothing on
    time). Yaksh approved `docs/brainstorming/chunk19/findings.md` as recommended. Applied: 60 new
    tests, 88 traps, 0012 alt (float division), 0105 alt made order-safe (`NULLIF`: the planner
    can divide before the join filters). Logs `applied-a.md`, `applied-b.md`. 871 existing tests
    keep their expected output (compared against the previous commit).
  - Data rules from his decisions are in the domain files: no future `left_on`, no space inside an
    applicant email, unique onboarding step names, every e-commerce order has a line; ids don't
    follow time in marketing, social, product-analytics and streaming; touches can share a
    moment; non-physio visits can carry a `referral_id` (healthcare: only 0086 uses referrals).
    CONTENT §3 has a new "Ids vs time" row.
  - Not applied (his "no" or skip): `23:59:59` and half-second ends, missing final `ORDER BY`,
    future leaving dates, dates outside a domain's years, unrealistic rows.
- **The four queued bugs:** runtimes rounded (`formatMs`), hints render inline code and the last
  hint's SQL coloured (`src/lib/hints.ts`, no `{@html}`), grader float pairing (`multisetDiff`
  rewritten, brute-force checked), engine chip no longer sticks when one engine file fails. All
  four expected-failure tests now pass normally. Known nit: 0055's last hint marks `ON` as code
  inside "whose ON holds".
- **E2E runners balanced by recorded time** (`tools/e2e-shard.ts`, `e2e/durations.json`,
  ARCHITECTURE §8): local slowest runner 108 s → 78 s; the CI effect shows on the next run.
  Re-record durations with `npx tsx tools/e2e-shard.ts record <report.json>` when tests change a lot.
- Checks: check clean, unit 607, build:problems 107/0/0, full build, Chrome e2e 448 passed (5.3 min).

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
