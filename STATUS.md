# Status

## Start here (handoff written 2026-12-10)

**v1 is live** at https://yaksh-patel.github.io/sql-atlas/. **Batch 10h (14 problems, 0094–0107)
is built and committed locally, not pushed** (2026-12-10). That makes **107 problems** (36 Easy /
40 Medium / 31 Hard). Batch 10g and chunk 12j are live (CI run 48554987681 green). **Chunk 12g
(home page and plan tiles decluttered) is live** and waits only on **Yaksh's final look** at
home, /plans/ and a plan page. Chunks 0–12 are done (the launch announcement is dropped: Yaksh,
2026-12-10, "ignore announcement part"; don't raise it). Habit for every push: check the run's
result before calling it live (a red CI never deploys; CI lessons below).

**Unpushed:** the 10g/12j STATUS commit and batch 10h (push with the next chunk, or sooner if
Yaksh asks; then check CI and the live site: 107 problems).

**Current chunk: 10i, content batch** (Yaksh, 2026-12-10, "lets go with next chunk"; PLAN →
*Chunk 10i*). Step 1: propose a list in `docs/brainstorming/interview-patterns.md` → *Batch 10i*
and **wait for Yaksh's approval** before starting writers. After 10i is built, **push** (10h +
10i + the STATUS commits make it a batch) and check CI and the live site. Phase 2 stays parked. 12h's first CI
run failed in *Compile problems (quality gates)* (run 48490788589; passes locally, logs need
sign-in); the rerun passed, so it looked like a one-off. If the gates fail again, it's not:
ask Yaksh for the log. **Pushes are batched** (Yaksh, 2026-12-10: each push runs Actions):
commit each chunk locally, push every 2–3 chunks (sooner only for a major change); list unpushed
commits here. PLAN → Backlog holds the unordered
extras; `docs/brainstorming/interview-patterns.md` holds the technique checklist for later batches.
Phase 2 (13 domain, 14–15 sign-in) is
**parked** for a long while (Yaksh, 2026-12-09), so don't propose it. Problem reviews (12c for
the launch set, batches 10d–10f) stay in the backlog: Yaksh, 2026-12-09, "I am solving each
problem at my pace and reviewing them alongside"; apply his lists whenever he brings them.

**Waiting on Yaksh (backlog, at his pace):** his review of batch 10h (judgment calls under *Batch 10h*); his review of batch 10g (judgment calls under *Batch 10g*); 12j's two questions (what counts as an active day; the shades and their steps; see its Done entry); 12i's two questions (where the star sits; whether notes belong in transfer links: they don't today) and its key choice (see its Done entry); a skim of the 12h wording (list in its Done entry); his final look at 12g (the judgment calls are in its Done entry); his review of batch 10f (judgment calls under *Batch 10f*); a try of the editor settings (12f: defaults and
the check's feel, see the Done entry); a look at the study plans on the live site; his review of batch 10e (judgment calls under *Batch 10e*); his review of batch 10d (judgment calls under *Batch 10d*); his look at the
custom-test UX (12b; the choices to confirm are in the Done entry below); his
detailed content review (that is chunk 12c; the judgment calls are under *Batch 10a/10b/10c*
below).

**Decided 2026-12-06 (Yaksh): a `json` category, small.** Add it to the taxonomy; 1–2 problems
in 10d (Easy: pull fields out of event properties and filter; Medium: unnest an order's items
array and aggregate); answers return plain columns, never jsonb; the rest of 10d stays on the
thin spots. Step list in PLAN 10d.

**Machine move:** Yaksh is giving up this Mac. Everything needed is in the repo; the README has
"Continue on a new machine". The personal site is a separate repo (`Yaksh-Patel.github.io`).

### Done on 2026-12-10
- **Chunk 10h, content batch** (14 problems, 0094–0107; list approved by Yaksh 2026-12-10).
  Seven parallel writers, two problems each, each in its own `_w10h-<name>/` (marketing, gaming,
  logistics, e-commerce, finance + hr, healthcare + streaming, product-analytics + social),
  domain files touched only by their writer (appended sections dated 2026-12-10), reviewed and
  merged here. The first launch hit the 5-hour spend limit before anything was written; resumed
  after the reset. 0094 click-through rate per campaign (E, weighted ratio) · 0095 conversion by
  experiment variant (E, A/B readout) · 0096 members who went quiet in November (E, anti-join,
  filter in ON) · 0097 where each player sits in the season (E, PERCENT_RANK vs CUME_DIST) ·
  0098 shipments still open at the end of March (E, three-valued logic) · 0099 orders by value
  band (E, bands + generate_series) · 0100 double-booked clinicians (M, overlapping pairs) ·
  0101 order totals at the price in force (M, as-of join) · 0102 review scores, wide to long (M,
  unpivot) · 0103 a loan's repayment schedule (H, recursive calculation) · 0104 FIFO cost of
  each dispatch (H) · 0105 linear attribution across touches (H) · 0106 accounts linked through
  shared devices (H, connected components) · 0107 MRR movements (H, MRR bridge). Full build
  107/0 errors/0 warnings; every trap caught by a hidden test; slowest reference/alt about 23 ms
  (writers trimmed generated tests where an alt went near 40 ms: 0100, 0104; dropped a 1 s
  correlated alt in 0107; added indexes in 0095/0096/0105 as 0074 did); largest compiled test
  342 KB (0105). Unit 588 (unchanged; the 512 KB custom-test check passes), Chrome e2e 400 →
  442, `npm run check` clean. Study plans: basics +5 (26), windows +3, dates +5 (22, blurb adds
  prices in force and schedules), interview warm-up +4 (25, blurb adds bucketing, unpivoting,
  overlapping bookings, A/B tests), Hard set +5. Checklist: 13 new technique rows, all covered.
  Category counts as planned (anti-joins,
  funnels, cohorts, pivoting 5; filtering, percentiles 6; recursive 7).
- **Chunk 10g, content batch** (13 problems, 0081–0093; list approved by Yaksh 2026-12-10).
  Seven parallel writers, each in its own `_w10g-<name>/` (finance, hr, social, streaming,
  gaming, e-commerce + healthcare, marketing + logistics + product analytics), domain files
  touched only by their writer (appended sections dated 2026-12-10), reviewed and merged here.
  0081 card spend vs the same month last year (M, YoY by month) · 0082 new subscriptions year to
  date vs the same days last year (H, partial-year YoY, leap days) · 0083 new and returning
  buyers each month (E, cohorts) · 0084 monthly retention triangle by join month (H, cohorts +
  pivot) · 0085 onboarding checklist drop-off (E, funnels) · 0086 referral to first session, in
  order and on time (H, funnel with windows) · 0087 mandatory training still to do (E,
  anti-join, NOT IN + NULL) · 0088 how often each survey question gets an answer (M, JSON
  `jsonb_each_text`) · 0089 full location codes for warehouse bins (M, recursive CTE + strings)
  · 0090 page load at the median and p90 (E, PERCENTILE_CONT) · 0091 contacts per customer
  across email and post (E, UNION ALL) · 0092 conversations from direct messages (M, sessions +
  unordered pairs) · 0093 days on leave in 2025, overlaps counted once (H, merge intervals).
  Full build 93/0 errors/0 warnings; every trap caught by a hidden test. One fix at merge:
  0084's generated test was 578 KB, over the 512 KB custom-test limit (the unit test "accepts a
  copy of every compiled test" caught it), so its sessions per active month went 1–6 → 1–4
  (426 KB; every trap still caught). Unit 588, Chrome e2e 361 → 400 (per-problem specs),
  `npm run check` clean. Study plans: basics +4 (21), windows +1, dates +3 (17), interview
  warm-up +2 (21, blurb adds JSON), Hard set +4 (section renamed *Medians, funnels, cohorts and
  growth*; 0093 under *Streaks and islands*). 0089 is in no plan. Checklist: every row now
  covered (YoY by 0081/0082; second scenarios 0092 sessions, 0093 merging).
- **Chunk 12j, activity calendar and streaks** (built by me, no agents; `19f1634`, pushed with batch 10g).
  - **Store**: new key `sql-atlas:v1:activity` = `{ "2026-12-10": { runs, submits, solved } }`
    on the browser's local date; `solved` = problems solved for the first time that day (a
    re-solve or a slow answer isn't). `recordRun` / `recordSubmit` add to it; `activity()`
    reads it fresh (another tab may write it). Pure rules in the new `progress/activity.ts`
    (day keys, cleaning, back-fill, merge). **Back-fill**: when the key is missing it's rebuilt
    from kept submissions, `firstSolvedAt` (plus its accepted submit when that's no longer
    kept), and a last attempt that wasn't a kept submission (a Run); saved only if it found
    something, so an empty `/progress` visit doesn't block a later back-fill. Counts beyond the
    20 kept submissions can't be dated and are left out. Export file gains `activity` (no
    version bump); merge = per day the larger of each count (`MergeReport.activityDays`); a
    file without it is back-filled from its own history on import. **Transfer links carry it**
    (my call: the plan didn't say; it's small and chunk 13's progress forwarding would
    otherwise lose everyone's streaks). Reset leaves `{}` (backup holds the old log).
  - **Streaks / grid** (`stats.ts`): `streaks`, `calendar`, `activityLevel`, `dayLabel`,
    `dayTip`, `activitySummary`. Active day = ≥ 1 Submit. Current streak counts today, or ends
    yesterday while today is empty. Longest = whole log. Day arithmetic in UTC on the keys, so
    DST days stay one day.
  - **UI**: `ActivityCalendar.svelte`, an **Activity** card under the rings on `/progress`:
    53 Monday-first weeks (future days blank), month labels, Mon / Wed / Fri, current and
    longest streak top right, "Active on n days in the last year" and a Less → More scale
    below. Shades by submissions, fixed steps **1 / 2–3 / 4–6 / 7+** (new tokens `--heat-0…4`:
    accent mixed 28/52/76/100% over the card; dark gets its own empty grey `#1f292f` since
    `--bg-alt` is darker than a dark card). Tooltip on hover or keyboard: "3 submissions, 1
    solved, 4 runs · Thu 4 Dec" (runs added, my call; year shown outside the current one). The
    grid is `role="application"` with the summary as its label (plan said "one image"; an image
    can't take arrow keys in a screen reader's browse mode), focusable, arrows / Home / End
    move day by day, each announced in a polite live region. Placeholder of the same height
    before mount. Home unchanged.
  - Tests: unit 566 → 588 (`activity.test.ts`: local dates in UTC / Kolkata / Los Angeles, US
    DST both ways, month / year / leap edges, cleaning, back-fill, merge; store: counting,
    back-fill once without double counting, other tab, import merge + older file, transfer,
    reset, damaged log; `stats.test.ts`: streaks across edges and DST, levels, grid shape,
    month labels, tooltip, summary). Chrome e2e 355 → 361 (`activity.spec.ts`: empty year,
    seeded cells / streaks / summary, hover + keyboard + live region, axe both themes with a
    seeded year, a real Submit landing on today's cell); the new spec also passes in Firefox
    and WebKit. `npm run check` clean. Screenshots checked in both themes, empty and with a
    year of seeded activity, hover and keyboard focus.
  - **For Yaksh**: (1) what counts as an active day: Submit only today (a Run-only day is
    blank and breaks a streak; the tooltip still lists its runs); (2) the shades and steps
    (1 / 2–3 / 4–6 / 7+ submissions, fixed rather than scaled to your busiest day, so a cell
    means the same thing all year); (3) whether transfer links should carry the log (they do).
- **Chunk 12i, bookmarks and notes** (built by me, no agents; pushed as `e029a0f`).
  - **Store** (`ProgressStore` only): `isBookmarked`, `bookmarks()` (slug → savedAt),
    `setBookmark(slug, on)`, `note(slug)` ('' when none), `notedSlugs()`, `saveNote(slug,
    text)`. Keys `sql-atlas:v1:bookmarks` (`{ slug: { on, at } }`, kept parsed like the
    progress blob, dropped on that key's `storage` event) and `sql-atlas:v1:note:<slug>`
    (`{ text, savedAt }`, ≤ `MAX_NOTE` 5,000). A removed bookmark stays as `on: false` and a
    cleared note as empty text, both dated, so importing an older file can't bring them back
    (my call for notes too; the plan only asked it for bookmarks). Export file gains `bookmarks`
    and `notes` (no version bump); merge: per problem the newer change wins, ties keep local;
    `MergeReport` gains `bookmarks` (added or removed) and `notes`. Transfer links carry
    bookmarks, not notes. Reset clears both (they are in the backup).
  - **Workspace**: a star button right after the title (`aria-pressed`, fixed label "Bookmark",
    title says what a press does; fills in `--star` with a small pop). Shortcut **Shift+Alt+S**
    from anywhere on the page, the editor included (window `keydown` on `e.code`, since Option
    changes `e.key` on a Mac), announced in the live region; in the shortcut sheet as a new
    *Problem* group. **Notes** tab after Submissions: monospace textarea filling the pane,
    saved 400 ms after typing and on blur / Prev / Next / leaving, "Saved" in faint text, a
    counter from 4,500, `maxlength` 5,000, an alert if storage refuses; a hollow accent dot on
    the tab when there's a note.
  - **List**: a gold star and a note mark after the title (display only), both in the legend.
    **Bookmarked** is the last Status option, under a rule (MultiSelect options take
    `divider`); it sits in `status=` (`status=todo,bookmarked`) but **narrows** the others
    (AND), so "Not started + Bookmarked" means bookmarks not started yet (my call: OR would
    make that view impossible). Its count is the view it would leave. **/progress**: "★ n
    bookmarked" in the totals line, linking to `/problems/?status=bookmarked` (shown only when
    n > 0); import report, transfer prompt, export / transfer / reset copy mention them.
  - New token `--star` (`#b07d00` / `#f5c542`, 3:1 on surface, bg, bg-alt; tested), apart from
    `--medium`. `MarkIcon.svelte` draws the star and the note mark.
  - Tests: unit 545 → 566 (store, merge, filters, token); Chrome e2e 349 → 355
    (`bookmarks-notes.spec.ts`: star + reload + shortcut from the editor, list marks + filter +
    AND + /progress link, note survives reload and Prev/Next, counter + cap, axe both themes;
    the keyboard test in `a11y.spec.ts` now expects Notes as the last tab). The new spec also
    passes in Firefox and WebKit. `npm run check` clean. Screenshots checked in both themes.
  - **For Yaksh**: where the star sits; whether notes should go in transfer links (not today:
    length, and they're private); the key (Shift+Alt+S: Shift+Alt+B would read better but, as
    far as I recall, Chrome on Windows/Linux uses it to focus the bookmarks bar; on a Chromebook Alt+Shift+S opens the
    system status area, so the star button is the way there); whether "n bookmarked" on
    /progress should show at 0 too.
- **Chunk 12h, "explain this error" helper.** Under Postgres's message, two lines, **What it
  means** and **Try**, with names filled in, in Run's error box (custom-test runs too), a Submit
  error verdict, and the check-as-you-type hover (`renderMessage`; the plain text goes to the
  lint panel and screen readers). `src/lib/errors/explain.ts` is an ordered rule list (SQLSTATE
  + message regex + sample queries); `ErrorHelp.svelte` renders it, backticks as code. Run and
  Submit errors now carry `code` and the raw `position`; check results carry `code`. Unknown
  errors show nothing extra. The timeout box now also names a recursive CTE that never stops
  (Postgres raises no error for that; probing showed a recursive CTE without UNION just runs).
  - Tests: unit 428 → 545 (`explain.test.ts`: every sample run in PGlite through the cursor
    *and* `checkInSchema`, must hit its rule; plus fill-in cases); Chrome e2e 342 → 349
    (`error-help.spec.ts`: GROUP BY, did-you-mean, alias in WHERE, Submit, unknown error,
    tooltip, axe both themes). `npm run check` clean. Screenshots checked in both themes.
  - Probing PGlite found: a CASE/UNION/COALESCE mixing `'x'` and a number is 22P02, not 42804
    (42804 only for e.g. boolean vs integer); `SELECT user` silently returns the current user and
    `JOIN user` works, so `user` only errors in some places; `= NULL` isn't an error (out of scope).
  - **For Yaksh, the wording (skim; ids are `data-error-help` values):** GROUP BY: `group-by`
    (grouped, column not in GROUP BY), `group-by-missing` (aggregate with no GROUP BY),
    `aggregate-in-where` (→ HAVING or a subquery total), `nested-aggregate`. Names:
    `column-case` ("Amount" in quotes), `double-quoted-text` ("paid" → 'paid'),
    `alias-in-where`, `column-qualified` (`o.amout`: did you mean / it's in the other table),
    `column-unknown` (did you mean / that table isn't in the query), `table-unknown` (did you
    mean, else lists the tables), `missing-from`, `alias-required` (`orders.id` after aliasing
    `o`), `ambiguous-column` (names both `t.col`), `duplicate-alias`. Syntax: `backtick`,
    `limit-comma` (`LIMIT 10, 5` → `LIMIT 5 OFFSET 10`), `top`, `unterminated-string`,
    `trailing-comma`, `over-brackets`, `cte-brackets`, `clause-order`, `reserved-word`,
    `keyword-typo` (FORM → FROM), `missing-comma`, `close-bracket`, `open-bracket`,
    `end-of-input`, `union-columns`, `subquery-columns`, and a general `syntax` line for any
    other syntax error (judgment call: it's generic, "the slip is usually just before that
    point…"; drop it if it reads as noise). Types: `operator-types` (timestamp − 7 → INTERVAL;
    text vs number), `function-foreign` (DATEDIFF, IFNULL, GROUP_CONCAT, LEN… → Postgres
    equivalents), `function-arguments` (ROUND on double precision, DATE_TRUNC args swapped,
    TO_CHAR without format, STRING_AGG on numbers, EXTRACT on text, else the signature),
    `function-unknown` (did you mean, from the editor's function list), `branch-types`,
    `not-boolean`, `bad-interval` ('1 week' → INTERVAL), `bad-value`, `date-out-of-range`,
    `number-out-of-range`. Windows etc.: `window-in-where`, `window-needs-over`, `not-window`,
    `any-needs-array`, `distinct-order-by`, `distinct-on-order`, `position-not-in-list`,
    `recursive-shape`. Run-time: `subquery-rows`, `division-by-zero` (NULLIF), `bad-regex`.
- **Chunk 12g, home page and plan tiles decluttered** (built in parallel: I wrote the shared
  pieces, one agent did the plan tiles and pages, one the home page; then I merged, built, ran
  everything and checked screenshots in both themes, empty and with progress).
  - Shared: `DifficultyBar.svelte` (segmented Easy→Medium→Hard bar, `sm` 4 px / `md` 6 px), used
    by the problems page header, the plan tiles, a plan's page and the home Study plans tile.
    `planTally` gains `solvedBy` (solved per difficulty).
  - **Plan tile** (`PlanCard.svelte`, `compact` variant gone, no blurb): title + →, one row per
    difficulty the plan has (label in `--easy/--medium/--hard`, `solved / total` in tabular
    figures, slashes aligned), a Total row (`[data-plan-solved]`, text `2 / 9`), the bar. Titles
    that wrap push nothing: tables and bars line up across a row, so one-level plans (SQL
    basics, Hard set) have space above their rows. **/plans/**: kicker and lede gone (lede is
    the meta description), 3 tiles per row. **Plan page**: unchanged apart from a small
    Easy/Medium/Hard `solved / total` list plus the bar on the right of the summary card (the
    card was half empty).
  - **Home**: one-line `h1` "Practise PostgreSQL in your browser" + Browse problems; three equal
    tiles: Continue/Start (kicker "Start with" / "Up next", helper "6 hidden tests" / "Last
    tried 3 h ago"), Your progress (Ring with the overall % in the centre, rounded down,
    `[data-home-pct]`; `30 / 80 solved`, "n attempted", level bars as counts), Study plans
    (`[data-home-plans]`; **revised same day at Yaksh's ask**: the stacked bars didn't read, so
    "Study plans" is now the tile's title in the Continue title's face and size, "5 plans" small
    under it, then each plan's name with `solved/total`, `[data-plan-row][data-solved]`);
    Practise by topic as compact chips. Hero copy, demo figure, plan band and Featured are gone
    (`featured()` removed from `stats.ts`). About already said no sign-up / progress stays in
    this browser, so nothing moved there. `Ring` gained an optional centre snippet and
    `caption={false}` (visually hidden label); existing callers unchanged.
  - Tests: unit 430 → 428 (featured's test removed, planTally's extended); Chrome e2e 340 → 342
    (ring rounds down: 79/80 reads 98%; home focus order Browse → Start → progress → plans →
    first topic). `npm run check` clean. An `aria-label` I tried on plan tiles failed axe
    (`label-content-name-mismatch`), so the tile's link name is its full text.
  - For Yaksh to judge: the empty space above one-level plan tiles;
    the kickers and helper lines on the Continue tile.
- **Chunk 10f, interview-pattern batch** (15 problems, 0066–0080; list approved by Yaksh
  2026-12-10). Step 1–2: the technique checklist (`docs/brainstorming/interview-patterns.md`),
  coverage checked against the reference solutions (no reference used `LEAD`, `STRING_AGG`,
  `FIRST_VALUE`/`LAST_VALUE`, `ROLLUP`, `GREATEST`/`LEAST` or `SUM() OVER ()`). Step 3: one
  problem per missing or partial technique, plus a second consecutive-runs problem. Six
  parallel writers (domains paired so no two touched one house-style file), each in
  `_w10f-<name>/`, reviewed and merged here. 0066 cast list (E, STRING_AGG) · 0067 card spend
  share (E, SUM() OVER ()) · 0068 parcels on the first van (E, running total to a cap) · 0069
  runner-up daily actives (E, second-highest distinct, NULL row) · 0070 every clinic × visit
  type (E, CROSS JOIN grid) · 0071 missing cheque ranges (M, LEAD) · 0072 headcount with
  subtotals (M, ROLLUP + GROUPING) · 0073 orders beside first and latest (M, LAST_VALUE frame)
  · 0074 DM reply rate without bans (M, one table in two roles) · 0075 first-round pairings (M,
  adjacent rows, byes) · 0076 over budget three days running (M, islands on calendar days) ·
  0077 features that grew every month (M, strict growth, empty months 0) · 0078 median from a
  histogram (H) · 0079 applicant records to merge (H, dedup + survivor rule) · 0080 tiered
  volume discount (H, marginal bands). Full build 80/0 errors/0 warnings, every trap caught by
  a hidden test, every reference/alt under ~40 ms; `npm run check` clean, unit 430, Chrome e2e
  295 → 340 (the per-problem specs grow with the problems). In this sandbox Playwright can't write
  trace files (EPERM in `test-results/`): run e2e with `--trace off --output <scratchpad dir>`. Study plans: basics +3 (17), windows +6, dates +2 (14), interview warm-up +4 (19, blurb
  lists the new patterns), Hard set +3; blurb counts updated. 0072 (ROLLUP) is in no plan.
  - House styles extended (appended sections): streaming (`cast_credits`,
    `watch_time_histogram`), finance (`transactions.merchant_category`, `cheques`), hr
    (`employees.level` L1–L6, `applicants`), e-commerce (trade accounts: `trade_lines`,
    `volume_tiers`), product-analytics (`daily_actives`, `feature_uses`), logistics
    (`loading_queue`, 150 kg first van), healthcare (`visit_types`, `appointments.clinic_id`
    and `.visit_type`), social (`direct_messages`, `users.banned_at`), gaming
    (`tournament_entries`), marketing (`campaigns.daily_cap`, `ad_charges`).
  - One unexplained failure: the first `npm run build` after the merge failed in `vite build`
    (output lost); two reruns passed clean. If CI fails in build:site, look there first.
- **Chunk 12f, editor extras** (all four built). A **gear** in the editor toolbar
  (`EditorSettings.svelte`, MultiSelect's open/close rules) opens four switches, saved in prefs
  (`editorSettings()` in `prefs.ts` fills defaults) and passed to both editors:
  - **Check as you type** (on): the investigation found it cheap, so it was built. PGlite's
    `describeQuery` = Parse + Describe: Postgres parses and resolves names without executing
    (`pg_sleep(5)` and an endless recursive CTE return at once), ≈ 1.7 ms with the transaction.
    Worker `check` message → `checkInSchema` (session.ts) on t0; `engine.check()` is not queued
    and skips (null) unless the engine is ready, idle and on this problem, so Run is never
    delayed; a skipped check keeps the old underline. Editor: `src/lib/editor/check.ts`
    (`@codemirror/lint`, 750 ms, wavy `--fail` underline, message on hover; `errorRange` picks
    the word, quoted name, or last character at end of input). A query that parses but isn't a
    SELECT gets Run's message on its first keyword (`queryStart`). Found on the way: a check made
    while the engine boots is skipped and nothing re-ran it; the page now re-checks after
    `engine.whenIdle()` (`forceLinting` alone does nothing then; `recheck()` dispatches an
    effect the linter's `needsRefresh` reacts to). Main editor only, not the custom-test rows.
  - **Coloured brackets** (on): `src/lib/editor/brackets.ts`, depth from the syntax tree (so
    strings and comments don't count), three tokens `--syn-bracket-1..3` (blue, magenta, gold),
    same contrast bars as the other syntax colours. The highlighter's punctuation span sits
    inside the mark, so the theme colours `.cm-bracket-N *` too.
  - **Indentation guides** (on): `@replit/codemirror-indentation-markers`, first level shown,
    cursor's block darker, tokens `--indent-guide(-active)` (decorative; tested to show and stay
    below `--text-faint`). This exposed that CodeMirror's `indentUnit` was never set: Tab and
    auto-indent used 2 spaces while the formatter writes 4. Now 4 everywhere.
  - **Vim** (off): `@replit/codemirror-vim`, a separate 122 KB chunk fetched on first use
    (`src/lib/editor/vim.ts`), block cursor in the accent, mode line under the editor. Run,
    Submit, Format, Wrap still win (Prec.highest); the wrap-selection-in-brackets keys stand
    down outside insert mode (`(` and `"` are Vim motions and registers); Escape arms
    CodeMirror's Escape-then-Tab itself so keyboard users can still leave.
  - Tests: unit 387 → 430 (brackets, errorRange, checkInSchema, queryStart, prefs, tokens); e2e
    287 → 295 (`editor-extras.spec.ts`: menu focus rules, each switch on/off and remembered, Vim
    modes + Run + Escape-Tab, the check incl. after boot, axe with menu, underline and mode line
    in both themes). The two editor specs also pass in Firefox and WebKit. Screenshots checked
    by eye in both themes.
  - For Yaksh to judge: the defaults (check, brackets, guides on; Vim off), and whether the
    check's underline while mid-typing feels noisy (it waits 750 ms after the last key).
- **Chunk 12e, study plans** (five plans, approved as drafted by Yaksh). `problems/_plans.yaml`
  (checked by the build: unknown slugs, repeats in a plan, duplicate plan slugs), compiled into
  `index.json` as `plans` (`DATA_VERSION` 4). Pages: `/plans/` (cards) and `/plans/<slug>/`
  (ring, Continue to the first unsolved step in plan order, steps under section headings); a
  **Study plans** link in the header and a band of compact cards on home; a problem opened with
  `?plan=` shows *Step N of M in <plan>* and moves Prev/Next within the plan (the last step's
  Next is **Plan**), and an accepted Submit says *Next in plan →*. Helpers in `src/lib/plans.ts`
  (`PlanCard.svelte` for the cards); sitemap now 74 URLs. No new storage keys.
  - Tests: unit 377 → 387 (plan helpers, plan checks); e2e 281 → 287 (`plans.spec.ts`, axe on
    /plans/, a plan with progress and a workspace opened from a plan in both themes, Study plans
    in the nav test, sitemap count). Screenshots checked by eye in both themes.
  - The window-functions plan has 16 problems (I said 17 when drafting; the list is as drafted).
- **Chunk 10e, content batch** (12 problems, 0054–0065; list approved by Yaksh 2026-12-09,
  written by five parallel writers, one per domain, each in its own scratch problems folder,
  then reviewed and merged here). 0054 rank within guild (E, RANK + NULLS LAST) · 0055 members
  by posting activity (E, CTE) · 0056 time since previous scan (E, LAG) · 0057 unique newsletter
  subscribers (M, strings) · 0058 win-back offer (M, filtering) · 0059 drivers with a perfect
  month (M, having) · 0060 PC and console, never mobile (M, set-op precedence) · 0061 kill feed
  from match logs (H, regex strings) · 0062 healthy moderation record (H, having + NULLs) · 0063
  reconcile lab exports (H, EXCEPT ALL) · 0064 top reaction per community (H, json) · 0065 ward
  occupancy at shift change (H, range join). Every explanation meets rule 8 (trimmed 0055 and
  0060); every trap is caught by a hidden test; slowest reference/alt on a generated test is
  about 43 ms. Full build 65/0 errors, `npm run check` clean, unit 377, Chrome e2e 281.
  - House styles extended: gaming (`guild_members`, `sessions.platform`, `match_log`), social
    (`communities`, `reports`, `posts.community_id`, `posts.reactions`), healthcare (lab exports,
    an inpatient unit: `wards`, `stays`, `report_period`; intro reworded, since it said "no
    clinical details": bare lab numbers only), marketing (`newsletter_signups`, `customers`,
    `suppression_list`), logistics (`parcel_scans`, `shipments.driver_id`).
  - The gaming writer ran into the weekly limit just before it reported back; its three
    problems were complete and built clean, so I reviewed them, wrote its house-style section and
    merged them.
  - Not looked at by eye: how 0061's log lines and 0063's two exports read in the Tables tab
    (axe and the render e2e pass). Worth a glance on the live site.

### Done on 2026-12-09
- **Chunk 12d, slow but correct answers** (option 3, Yaksh's pick). On Submit, a test that goes
  past 3 s is run once more with up to 20 s (`SLOW_CHECK_MS`, `recheck` in `submitAll`). Right
  output then: the pill turns amber ✓ (*slow*), the remaining tests still run, and if everything
  passes the verdict is **Correct, but too slow**: each slow test with its time and a hint
  (quadratic subqueries, self-joins). Stored as verdict `slow` ("Too slow" in Submissions and on
  /progress), never solved. Wrong output on the second run is a wrong answer with the diff; past
  20 s, or stopped, a timeout that says so. While the second run goes, the tests panel says
  "Test N went past the 3 s limit. Running it again…" with a **Stop** button
  (`engine.stop()`, kills the worker). Run and custom tests keep the plain 3 s.
  - Tests: unit 370 → 377 (recheck paths, announcement, store); e2e: "correct but too slow" on
    0007 (the reference plus `pg_sleep(4)` only on its large test), and the runaway test now
    checks the second run and Stop (it would otherwise wait out 20 s); axe on both new states
    in both themes. About page and ARCHITECTURE §3/§5, PRODUCT updated.
  - Not done: 0040's removed `NOT EXISTS` alt stays removed (gate 10 still wants every alt
    under 1 s at build time; a slow alt would now show as "too slow" to anyone who writes it,
    which is the point).

### Done on 2026-12-06, newest first
- **Chunk 10d, content batch** (13 problems, 0041–0053; written by parallel agents, reviewed
  here). JSON groundwork first: `json` in the taxonomy, CONTENT rule 9 (answers return plain
  columns, never jsonb), JSONB functions in the editor catalogue, `json`/`jsonb` typed literals
  accepted in custom tests. Problems: 0041 slow searches by entry point (E, json) · 0042 parcels
  and weight per depot (M, json, unnest) · 0043 every map in rotation (M, having/division) · 0044
  back after two weeks (M, lag) · 0045 stock-take changes (M, set-ops/full join) · 0046 clicks per
  campaign tag (E, regex) · 0047 median time between funnel steps (H) · 0048 shared phone numbers
  (E, regexp_replace) · 0049 reshare chains (H, recursive) · 0050 working days per absence (M) ·
  0051 card-spend quartile movers (M, NTILE) · 0052 revenue retention by cohort (H, pivot) · 0053
  nested gift bundle prices (H, recursive bill of materials). Every explanation meets rule 8
  (largest quoted block: 3 lines). Gate 10: slowest reference/alt is 0049 alt1 at 351 ms.
  - Found on the way: a type error in 0043's generator (`as const` narrowing; `npm run check`
    caught it, the build didn't), and a flaky e2e (`pages.spec` submissions test read the
    editor once right after a click; now `expect.poll`, 21/21 on repeat).
  - Looked at: jsonb values in output and sample tables, both themes. They read fine; long
    values are cut at the column edge like any long text, and in the Tables tab the jsonb column
    sits behind a horizontal scroll at the default pane width (left as is; the statement shows
    an example of the JSON).
- **Copy to custom test** (Yaksh's ask after 12b). He couldn't find *Run on this test*: it was
  hidden whenever the failure was on test 1, the example, which is the usual case. Now every
  failure gets the action row: *Run on this test* (hidden tests) and *Copy to custom test*
  (any test, two clicks to replace an existing one), which copies the test's INSERTs, points Run
  at it and opens the tab. Custom tests may now be 512 KB (was 64 KB) so the 20 large generated
  tests (67–314 KB) can be copied; the checker uses sticky regexes so that stays linear. A unit
  test copies all 323 compiled tests through the checker (needs `build:problems` first, as CI
  does). E2e: a failure on the example; a two-click replace with the 173 KB generated test of
  0007, run beside the reference and saved at full size. Unit 370, Chrome e2e 203.
- **Chunk 12b, custom tests** (Yaksh: "self adding a test … similar to LeetCode"). A third
  results tab, **Custom test**: "+ Create a custom test" copies the example's rows as `INSERT`
  text into a second editor (empty tables get a commented template) and points Run at it; Run
  shows your output beside the **reference solution's** output on those rows (`SideBySide`
  with a "Reference solution" side), under a banner with *Edit it* / *Back to the example*.
  Reset to example and Delete are two-step. Bad rows show in the tab with the line marked.
  - Choices for Yaksh to confirm: INSERT text rather than a grid; a tab rather than a selector
    by the Run button; creating a test points Run at it (⌘↵ then stays on it until "Back to
    the example"); one test per problem in the UI (storage keeps a list, up to 10, so named
    tests need no migration); a custom Run counts as a Run (marks *attempted*, like any Run) but
    never solves anything; custom tests travel in export files but not transfer links.
  - Guard: `src/lib/custom-test.ts` `checkTestInput` accepts only `INSERT INTO <problem table>
    [(cols)] VALUES` with plain values (numbers, strings, NULL, DEFAULT, booleans, typed literals,
    `::` casts); checked on the page and again in the worker. Postgres validates the values.
  - Engine: `custom` worker message → schema `tcustom` (`loadCustomSchema`, one exec, so a bad
    row leaves nothing half-loaded); `engine.runCustom` reloads it after a restart or problem
    change. Store: `sql-atlas:v1:custom:<slug>`, in export/import (optional `customTests` field,
    no version bump), reset, and the import report.
  - Found on the way: axe's scrollable-region-focusable fires on any editor whose text
    overflows (the main editor too, never caught because its tested text was short). Fixed in
    `SqlEditor` (`tabindex="0"` on `.cm-content`), plus a `label` prop.
  - Tests: unit 346 → 368 (`custom-test.test.ts`, session, store, merge, announcements); e2e
    `custom-test.spec.ts` (create/run/edit/reload/reset/delete; bad rows; runaway → restart →
    rows reloaded; Submit and solved status untouched) green in Chrome, Firefox and WebKit and
    on `--repeat-each 3`; axe on the tab's four states in both themes. Chrome e2e 201 green.
- **Wrong-answer view** (`b594f01`, Yaksh's asks): your output and the expected output sit in
  their own labelled frames (✗ red "Your output", ✓ green "Expected"; `SideBySide.svelte`,
  shared by Submit and Run). A failure past the example offers **Run on this test**: Run then
  uses that test's data (banner "Run uses test N · Back to the example"; page state `runOn`,
  `outcomeOn`) and shows the expected output beside yours with differences marked. e2e in
  `submit.spec.ts` ("a failed test can be run with Run…").
- **Editor selection** (`28d2137`): one-word/one-line selections were barely visible because the
  current-line tint (text layer) sat above the selection layer. The tint now shows only on lines
  with a bare cursor (as in VS Code; `cursorLine` plugin in `SqlEditor.svelte`), `--selection` is
  a bit stronger (light 0.22, dark 0.24), capped by a 3:1 syntax-on-selection test.
- **Personal site** (`Yaksh-Patel.github.io`): SQL Atlas band opened (`65eb99e`), then both
  open-resource bands moved to a new **Resources** nav tab and page (`/resources/`, `a534ac2`,
  live); the home page no longer has an Open resources section. Root `robots.txt` lists SQL
  Atlas's sitemap (it must keep the site's own `Sitemap:` line, since a hand-written file stops
  jekyll-sitemap generating one).
- **Chunk 12** (`d1e0524`, live): launch README (how grading works, why the tests can be
  trusted, how to contribute), issue forms, About final, CONTENT rule 2 fixed (numbers compare
  by value). Page-view counter deferred.
- **CI fixes** (`edbec6b`): Submit shortcut-label contrast (Linux only), gate 10 out of test
  rebuilds. See CI lesson 2.
- **Chunk 11** closed: Yaksh checked the live site, "looks good"; Firefox/Safari pass (below).

**Numbers now:** 53 problems; `npm test` = 377 green; `npm run check` clean; Chrome e2e 245 (CI
runs them); `npm run test:e2e:browsers` (Firefox + WebKit, local only) last full run before 10d:
369 green, 17 skipped by design; 12d's two Submit tests also pass in both (2026-12-09).

## History

**Wrong-answer view (2026-12-06, Yaksh's asks):** your output and expected now sit in their own
labelled frames (✗ red "Your output", ✓ green "Expected"; `SideBySide.svelte`, shared by Submit
and Run). A failure past the example offers **Run on this test**: Run then uses that test's data
(banner "Run uses test N · Back to the example") and shows the expected output beside yours.
Custom test cases are chunk 12b (PLAN → Post-launch).

**Editor selection fix (2026-12-06, after launch prep):** Yaksh found one-word and one-line
selections barely visible. Cause: the current-line tint (text layer) sat above the selection
layer and washed it out. The tint now shows only on lines with a bare cursor (as in VS Code), and
`--selection` is a little stronger (light 0.22, dark 0.24), capped by a 3:1 syntax-on-selection
test in `tokens.test.ts`; e2e in `editor.spec.ts`.

**Chunk 11 (polish) closed 2026-12-06:** Yaksh checked the live site, "looks good". His detailed
review of the 40 problems is chunk 12c (PLAN → Post-launch). Lighthouse (desktop) 97–100
in every category on every page, list LCP 1.1 s on throttled 4G, CLS 0; contrast fixes;
axe-clean in every state in both themes; keyboard pass; screen-reader announcements; SEO
(canonical, Open Graph, Twitter card, per-problem OG images, sitemap); reduced motion verified;
Firefox and Safari (WebKit) e2e.

**Firefox / Safari (2026-12-06):** `npm run test:e2e:browsers` (Playwright's Firefox + WebKit,
local only; CI stays Chrome-only): 369 passed, 17 skipped by design. Chrome: 193 passed. What
it found and fixed:
- Firefox puts scrollable boxes in the Tab order, so the filter popover's option list was a
  dead Tab stop before the first checkbox → `tabindex="-1"` on the list (`MultiSelect.svelte`).
- Firefox would show a permission prompt for `navigator.storage.persist()` on the first solve →
  skipped in Firefox (`progress/index.ts`); Chrome still asks silently.
- Safari hydrates slowest: a test picked an import file before the handler existed → the
  progress page now sets `data-ready` once mounted, and the test waits for it.
- Firefox's driver rejects `insertText('')`: e2e helpers press Backspace to empty the editor.
- A cached engine data dir that can't be used now logs a console warning before starting fresh.
Skipped by design: in WebKit on macOS, Tab skips buttons and links (system keyboard-navigation
setting), so the four Tab-walk tests skip there; Playwright's WebKit empties Cache Storage on
reload, so the engine-cache test skips there; axe runs in Chrome only. **Known, accepted:** on a
first Safari visit the preloaded fonts download twice (~110 KB extra; WebKit doesn't match the
preload to the `@font-face` request); kept because the preload is what keeps CLS at 0.
**Not measured:** engine memory in Safari/Firefox (Playwright exposes no per-tab memory outside
Chromium); Yaksh can glance at Activity Monitor / `about:processes` on a real visit (~400 MB in
Chrome).

**Where things stand (2026-12-06):** chunks 0–10c done and live (40 problems); chunk 11 done; chunk 12 done bar the announcement; every v1 page exists. **Live at
https://yaksh-patel.github.io/sql-atlas/**; every push to `main` redeploys. PGlite is the engine
(spike: `docs/spikes/engine.md`). Built so far: theme tokens (contrast-tested), self-hosted
fonts, no-flash theme with toggle, header, footer, About, 404, the **problem list with filters**
(chunk 4), the **workspace layout** (chunk 5), **editor + Run** (chunk 6), **Submit** with
verdicts and diff (chunk 7), the **localStorage progress store** (chunk 8: statuses, drafts, last
20 submissions per problem, cross-tab sync, backups before any repair, export / import /
transfer link) and (chunk 9) the **Hints / Solution / Submissions** tabs, the **home page**
(continue-or-start card, progress card, featured problems, topics) and the full **`/progress`**
page (rings, topic bars, recent submissions, back-up tools, typed reset), and (chunk 9b) the
VS Code-style editor: find/replace, ⌘D, multiple cursors, box selection, format, Run selection,
hover help, function snippets, click to insert, wrap, shortcuts sheet. `npm run build` =
problems + site; CI builds, tests and deploys on `main`. `npm test` = 346 tests green;
`npm run check` clean; `npm run test:e2e` = 193 Playwright tests green (system Chrome; `npm run test:e2e:browsers` adds Firefox + WebKit locally; CI runs
them too; inside Claude's sandbox pass `--trace off`, it can't write trace files). Spike code
in `spikes/engine/` stays for the chunk 11 memory checks (its `node_modules` has `playwright-core`).

**Decided 2026-12-05 (Yaksh): Opus 5.5 for every chunk**; ignore the model tags in PLAN.

**Decided 2026-12-05 (Yaksh): desktop only for now** (window ≥ 1024 px; phones get a notice).

**Risks carried forward:** engine memory ~400 MB per tab in Chrome (not measurable in Safari/Firefox from Playwright);
engine download ≈ 5.3 MB gzipped from Pages on a first visit (now loaded on page open with a
progress chip; the data dir is cached, the engine files rely on the HTTP cache, `max-age=600`).

**Decided 2026-12-05 (Yaksh):**
- Name **SQL Atlas**, repo `sql-atlas`, storage prefix `sql-atlas:v1:`.
- Licence MIT for code (`LICENSE`), CC BY 4.0 for `problems/` (`LICENSE-CONTENT`).
- PostgreSQL only for v1.
- No domain for now; launch on github.io and migrate progress later (chunk 13).
- Engine files served from GitHub Pages, not jsDelivr (Pages gzips them; ARCHITECTURE §8).

**CI lesson (2026-12-06):** CI runs on Linux, so e2e tests must not assume ⌘ labels or Mac key
behaviour; check `navigator.platform` in the test as `pages.spec.ts` does. Read a failed run
without `gh`: `api.github.com/repos/Yaksh-Patel/sql-atlas/actions/runs` → jobs → the check-run
`annotations` endpoint (public; full logs need sign-in).

**CI lesson 2 (2026-12-06):** chunk 11's first two pushes failed CI and never deployed. (1) axe
checks the Submit button's shortcut label only on Linux ("Ctrl+Shift+Enter"; it skips the Mac's
⌘⇧↵ symbols), so a 4.1:1 contrast passed locally; the label's tint now darkens (7:1 both themes).
(2) The Submit e2e and the build unit test re-run the build, and gate 10 (1 s per query) tripped
under a busy CPU, dropping problems: test re-builds now pass `maxQueryMs: Infinity`, and the real
gate runs once in the "Compile problems" step. Reproduce CI-only flakes locally with
`CI=1 … --workers 12`. GitHub shows at most 10 error annotations per step, so one failure with
many soft assertions can hide the others.

**Decided 2026-12-06 (Yaksh), option A:** the Solution tab keeps the reference block; an
explanation quotes only the key line or two, never the whole query (CONTENT rule 8, `303b605`).

**Batch 10a (2026-12-06):** 13 Easy problems, ids 4–16, plus house styles for six new domains
(hr: Copperfern; finance: Quillfield Bank; streaming: Halcyon Reel; logistics: Tarnway
Logistics; healthcare: Willowbank Health; marketing: Brightfern). Written by four parallel
agents, reviewed by me (statements, rule 8, hints, originality). Every problem: 6–7 tests,
5–6 traps each caught by a hidden test, 1–3 alts; the submit e2e runs every reference, alt and
trap in the browser (105 e2e green). Judgment calls for Yaksh to check:
- 0004: leavers and unplaced (NULL-department) staff are excluded before the `>= 3` rule.
- 0005: no manager → `manager_name` NULL (not a label).
- 0008: the no-tie-breaker trap is caught because tied rows are stored highest id first.
- 0009: two counts side by side (`unique_viewers`, `plays`); unplayed titles show 0 and 0.
- 0012: denominator = completed + no_show; providers with none are left out; 1 dp.
- 0013: **each record with no email counts as its own patient**, so the plain
  `COUNT(DISTINCT lower(trim(email)))` is a trap. The main call to check.
- 0014: counts valid clicks only (`is_bot = false`), so the filter-in-WHERE trap bites.
- 0015: a campaign exactly at the average is excluded; NULL spend ignored in both places.
- 0016: `activity_date` must be a `date`; a `date_trunc` timestamp fails as different text.

**Batch 10b (2026-12-06):** 15 Medium problems, ids 17–31, by eight parallel writers (one per
domain), reviewed by me. 8–10 tests, 5–7 traps (all caught by hidden tests), 2–3 alts each.
New domains: gaming (Gravelpine Games), social (Lumenreed); tables added to finance
(`loan_status_changes`), hr (`salary_history`, int salaries, record_id not in date order),
marketing (`orders`, `clicks.visitor_id`). Judgment calls for Yaksh to check:
- 0017: every month from first to last delivered order appears (gaps as 0, via generate_series).
- 0018: cancelled orders ignored; gap in calendar days, ≤ 30; same-timestamp orders are 0 apart.
- 0019: one-row funnel; step 3 = a share strictly after the user's *first* note (team notes can
  be shared earlier); rates step-to-step; NULL rate when the denominator is 0.
- 0020: week 1 = the calendar week after the cohort week (not days 7–13 after each signup).
- 0021: the 7-day window reaches back into February for early March days.
- 0022: status as at the 2024 year end; same-time ties → higher change_id.
- 0025: percentiles explained without naming PERCENTILE_CONT (hints name it); ROUND needs a
  numeric cast, which is part of the lesson.
- 0026: always six rows (zero months included), four device columns.
- 0027: a shipment belongs to March by its *promised* date; quiet depots left out.
- 0028: "rebooked" = next non-cancelled appointment scheduled after the miss within 14 calendar
  days, same patient and provider; booking time ignored (no `booked_at`).
- 0029: last-click, 7-day lookback inclusive at both ends, ties → higher click_id, NULL row for
  unattributed orders; 7 traps (one over the usual 6).
- 0030: RANK positions (1, 2, 2, 4); `points_behind` NULL for position 1.
- 0031: the lightest Medium (self-join + DISTINCT, ~9 lines). Could be re-tagged Easy.

**Batch 10c (2026-12-06):** 9 Hard problems, ids 32–40, by nine parallel writers (one problem
and domain each), reviewed by me. 9–10 tests, 6 traps (all caught by hidden tests), 2 alts each.
Domain additions: hr (no cycles; reports of leavers move), e-commerce (split order lines),
finance (`opening_balance`, posting order), gaming (season boundaries, results), streaming
(`plans`, play intervals), logistics (`trunk_links`, hubs 9–12), healthcare (`duration_min`).
**New build gate 10** (CONTENT §4): the reference and every alt must run each test in under 1 s
in the build, since the browser stops a query at 3 s. It caught a correct-but-quadratic
`NOT EXISTS` alt in 0040 (15 s on the generated test), now removed. Judgment calls to check:
- 0032: a manager = a current employee with a current direct report; `levels_below` counts from 1.
- 0033: suggestions need ≥ 2 distinct followed people; top 3, ties → lower id; slug avoids a
  real network's feature name.
- 0034: season 2502; any non-win (loss, draw, left early) ends a streak; ties → earliest streak.
- 0035: lift = together × delivered ÷ (with A × with B), 2 dp; top 5 by together, then lift.
- 0036: sessions per day (not platform); a gap of exactly 30 min stays in the session; share
  as a percentage.
- 0037: posting order = posted_at then txn_id (backdated postings); 0.00 is not overdrawn.
- 0038: half-open play intervals, ends before starts at the same second; over the limit only.
- 0039: quickest by hours, then legs, then depot ids as numbers; hints are generous (they name
  the `hours::numeric` cast the recursive CTE needs).
- 0040: touching slots merge into one block; cancelled slots ignored.

**Batch 10g judgment calls** (for Yaksh's review):
- 0081: 2025 months only, compared with 2024 only (2023 never stands in); a 2025 month with no
  card spend has no row; `spend_year_before` 0 (not NULL) when 2024 had none, `growth_pct` NULL
  then; card purchase as in 0067. Reference is a self-join; `lag-lead` is tagged because the
  LAG(…, 12) trap is the lesson (an alt uses LAG over a calendar).
- 0082: cut-off = date of the latest `started_at`, whole day counted; a 29 Feb cut-off compares
  with last year through 28 Feb (Postgres's `- interval '1 year'`), not 1 Mar; last year's 29 Feb
  counts only from a March cut-off; counts subscriptions, not viewers; every plan shows (0, 0,
  NULL); ordered by tier (`screen_limit`, not an output column).
- 0083: every order counts (no status); 2025 months only, a month with no orders has no row.
- 0084: renamed "install" → "join" month (`players.joined_at`); a month is observable only once
  it has ended by the cut-off (0052 counts a started month: deliberate contrast); month 0 is a
  real share, not 100; never-played players are in the cohort; linked guest sessions before
  `joined_at` don't count; 7 traps (one over the 3–6 aim).
- 0085: each step counted on its own, not a strict funnel (checklist items go in any order);
  counts only, no percentages; retired steps' events ignored; a step needs a `completed` event
  (dismissed doesn't count).
- 0086: "first session" instead of "treatment" (house style stays administrative); completed
  appointments only; windows inclusive in calendar days; the earliest in-time assessment
  starts the 28-day clock (a repeat assessment doesn't restart it: the call most likely to be
  questioned); a session must be after the assessment's timestamp; by referral month. Index on
  `appointments.referral_id` (as 0074) keeps the alts fast.
- 0087: one row per current employee per missing mandatory course (CROSS JOIN, then anti-join),
  so the NULL trap is a correlated NOT IN, different from 0006; top of Easy; mandatory read
  from `courses.mandatory`; any completion, however old, counts.
- 0088: a present key means shown; JSON null, `""` or spaces-only are skips; `false` is an
  answer; `{}` allowed; unordered.
- 0089: zones and shelves can be skipped; aisles and bins padded to two digits, the rest not
  (`S10` tested); an orphaned bin is left out entirely; unordered (text order would put WH10
  before WH2).
- 0090: an all-timeout release still has a row (0 timed, NULL percentiles); 1 decimal; extra
  `timeouts` column; close in theme to 0025 but the Easy single-table version.
- 0091: Q3 2025 window and a `last_contact_on` date column (gives UNION a reason to drop rows);
  bounced emails aren't contacts; customers with no contact have no row; hint 3 sketches both
  branches.
- 0092: exactly 60 minutes of quiet starts a new conversation (0036 is the other way round:
  deliberate); no date window; same-second messages stay together. Medium, though CONTENT files
  sessionisation under Hard (one row per conversation, no stats on top).
- 0093: Friday and Monday leave are two spells (weekend gaps separate); all absence kinds count;
  year fixed to 2025; output adds `spells` and `longest_spell_days`.

**Batch 10h judgment calls** (for Yaksh's review):
- 0094: CTR as a percentage, 2 dp; every campaign has a row (LEFT JOIN), no stats → 0, 0, NULL
  rate; all-zero-impression days → NULL rate, impressions without clicks → 0.00; the zero case
  is only in hidden tests (a no-NULLIF trap would error on the sample); extra `inner-join` trap.
- 0095: experiment `upgrade_page_annual` (`control`, `annual_first`; a second experiment's rows
  ignored); assignment = first exposure, a purchase in the same second counts; a user seen in
  both variants dropped entirely; ordered by variant name (`annual_first` first); extra
  first-variant-wins trap.
- 0096: October and November 2025, half-open; replies count as posts; deactivated accounts left
  out (the nudge goes by email: a rule and trap beyond the approved row); a December comeback is
  still listed; one hidden test expects no rows; close to 0085's ON-vs-WHERE, but here it empties
  the whole answer.
- 0097: season 2503 fixed; shares are unrounded fractions 0–1, not percentages; a player alone
  in a region gets 0 and 1; the sample has no one-player region (the hand-written formula's
  divide-by-zero trap must run on the sample), the statement states the rule.
- 0098: new `shipments.status`, NULL = no scan yet, only `delivered` closes; March 2025 only, a
  pickup at exactly 1 April 00:00 is April; extra trap for sorting by id; one empty-answer test.
- 0099: nine bands 0–25 … 175–200 and 200+, lower edge in; every order counts (no status);
  labels `0-25` … `200+`, no £; lowest band first (sorting by label is a trap); count only.
- 0100: pair keyed by appointment id, smaller first; half-open slots; scheduled, completed and
  no-show hold time, cancelled don't; all time, no window; extra `overlap_minutes` column (gives
  the shorter-slot trap something to catch); one empty-answer test.
- 0101: half-open periods, an order at the change takes the new price; products can be off sale
  or withdrawn, but the statement guarantees each order line matches exactly one period (the
  LATERAL alt relies on it, the explanation says so); unrounded totals; extra `::date` trap.
- 0102: best quarter across all years 2023–2025, so ties go to the earlier year, then quarter;
  a never-reviewed person has no row; extra `quarters_reviewed` column (makes COUNT(*) a trap).
- 0103: interest = balance × rate ÷ 1200, rounded half up each month, before the payment; when
  the final payment equals the instalment exactly it is the last row (no zero row after); due
  dates counted from `issued_on` each time (31 Jan → 29 Feb → 31 Mar); every loan scheduled,
  whatever its status; added a `due_on` column and its trap; `loans.monthly_payment` is new.
- 0104: Tarnway central stores at Millbrook (new `stock_lots`, `stock_dispatches`); stock never
  runs out (guaranteed); ties by time then id; exact costs; extra `lots_used` column (a lot only
  touching a dispatch adds £0, so the `<=` overlap trap needs it): a lot counts only if it gave
  at least one unit.
- 0105: conversions are `orders`, not the `conversions` table; window inclusive at both ends
  (as 0029); unattributed orders, NULL visitor included, go whole into a NULL-channel row; each
  channel's **total** is rounded, so the rounded column can be off by a penny (sample: 7.99 for
  8 orders; the statement says "before rounding"). The approved row said credits add up to the
  conversions: true before rounding only. Extra `credited_revenue` column.
- 0106: login time ignored, any shared device links; one row per account (the naming account
  included); **trap changed**: UNION ALL capped at 4 hops instead of a never-ending UNION ALL (the
  build can't kill a runaway query; an uncapped one ran 20 s+ on the sample); the explanation
  still teaches the never-ending case and the k² cost.
- 0107: a viewer's MRR for a month = their **last charge** that month, not the sum (an upgrade
  month counts the new price once: the call most likely to be questioned); per viewer across
  subscriptions; refunds left out entirely; "new" = first month with a charge ever (a trial
  cancelled unpaid doesn't count); a same-month comeback is no movement; every month from the
  first to the last charge, quiet months as zeros; churn after the last month isn't reported;
  sample has 30 payment rows (over CONTENT's 8–20: a bridge needs six months of eight viewers).

**Coverage after 10h** (107 problems, E/M/H): aggregation 19/10/10 · anti-joins 3/1/1 · case-when
4/3/1 · cohorts 1/1/3 · ctes 1/5/12 · data-cleaning 2/2/2 · dates 7/18/12 · dedup 4/3/1 ·
filtering 5/1/0 · funnels 2/1/2 · gaps-islands 0/3/4 · having 2/3/1 · joins 10/9/5 · json 1/2/1 ·
lag-lead 1/8/1 · nulls 11/8/6 · percentiles 2/1/3 · pivoting 1/2/2 · ranking 2/5/5 ·
recursive-ctes 0/1/6 · running-totals 1/2/4 · self-joins 1/6/4 · set-ops 2/2/1 · strings 4/2/1 ·
subqueries 3/2/0 · window-functions 5/14/11. Domains: healthcare, streaming, product-analytics
10; the rest 11. Thin for a later batch: Hard filtering and subqueries; Medium filtering; Easy
gaps-islands and recursive CTEs; JSON (4).

**Coverage after 10g** (93 problems, E/M/H): aggregation 16/9/9 · anti-joins 2/1/1 · case-when
3/3/0 · cohorts 1/1/2 · ctes 1/5/10 · data-cleaning 2/2/2 · dates 5/16/9 · dedup 4/3/1 ·
filtering 4/1/0 · funnels 1/1/2 · gaps-islands 0/3/4 · having 1/3/1 · joins 7/8/3 · json 1/2/1 ·
lag-lead 1/8/1 · nulls 9/6/6 · percentiles 1/1/3 · pivoting 1/1/2 · ranking 2/4/5 ·
recursive-ctes 0/1/4 · running-totals 1/2/3 · self-joins 1/5/3 · set-ops 2/2/1 · strings 4/2/1 ·
subqueries 3/2/0 · window-functions 4/14/8. Domains: finance, hr, social 10; the rest 9. Thin for
a later batch: Hard case-when, filtering and subqueries; Easy gaps-islands and recursive CTEs.

**Batch 10f judgment calls** (for Yaksh's review):
- 0066: dramas 2021–2023; a title with no credits gets NULL `cast_list`; billing positions can
  skip numbers (10 after 9 tested).
- 0067: October 2025; refunds ignored (not netted); card = a non-NULL `merchant_category`; no
  integer-division trap (amounts are numeric in the house style).
- 0068: limit fixed at 150 kg in the statement; weights > 0 so `<= 150` equals "stop at the
  first overflow"; `loaded_kg` in the output.
- 0069: always exactly one row; NULL (not-yet-rolled-up) days left out; one test inserts no
  rows (the empty table), a first for the site.
- 0070: clinic × visit type, not vaccines (healthcare keeps clinical detail out); completed
  visits only; withdrawn visit types left out; two traps give identical wrong output (both kept).
- 0071: a repeated number is issued once, never a gap; NULL numbers ignored; accounts with no
  gaps have no rows.
- 0072: `department_id` is an output column (names repeat across offices); the ORDER BY is
  described in words only (SQL would give away GROUPING()); not in any study plan.
- 0073: `returned` doesn't count as delivered; the half-year picks the rows, first/latest look
  at all time; extra `change_from_first` column.
- 0074: replies are rows (`reply_to_message_id`), so the NOT IN trap has real NULLs; a message
  at exactly `banned_at` counts as banned; bans can be backdated; days with no messages left
  out; **first schema with an index** (on `reply_to_message_id`: the natural EXISTS answer took
  ~250 ms on the generated test without it).
- 0075: withdrawn players keep their row (`withdrawn_at`); neighbours pair (1v2, not 1vN), the
  statement gives the reason; the bye takes the cup's last match number.
- 0076: new `ad_charges` table (several per day) and `campaigns.daily_cap`; NULL cap is never
  over; equal to the cap isn't over; overspend unrounded.
- 0077: January is not compared (may be 0); sample is 32 rows (six months of growth needs ≥ 15
  rows per feature).
- 0078: an all-zero genre gets total 0 and NULL median; median unrounded (ends .0 or .5); no
  expansion alt (2.7 M plays on the generated test); close in theme to 0025, different lesson.
- 0079: email normalised by TRIM (spaces only) + lower; survivor = most filled fields, then
  earliest, then lowest id; ordered by `removed_id`. Its `no-id-tie-break` trap is caught by
  storage order (as 0051's): if that changes, the build fails loudly.
- 0080: categories ended as joins/aggregation/nulls (the reference has no CASE), so Hard
  case-when stays thin; empty tier table legal; discount rounded once per line.

**Coverage after 10f** (80 problems, E/M/H): aggregation 12/8/8 · anti-joins 1/1/1 · case-when
3/3/0 · cohorts 0/1/1 · ctes 1/5/7 · data-cleaning 2/2/2 · dates 3/14/5 · dedup 4/3/1 · filtering
4/1/0 · funnels 0/1/1 · gaps-islands 0/2/3 · having 1/3/1 · joins 5/8/2 · json 1/1/1 · lag-lead
1/6/1 · nulls 7/5/5 · percentiles 0/1/3 · pivoting 1/1/1 · ranking 2/4/5 · recursive-ctes 0/0/4 ·
running-totals 1/2/3 · self-joins 1/4/3 · set-ops 1/2/1 · strings 4/1/1 · subqueries 2/2/0 ·
window-functions 4/12/7. Domains 8 each. Thin for a later batch: Hard case-when, filtering and
subqueries; Easy percentiles, funnels/cohorts, gaps-islands.

**Batch 10e judgment calls** (for Yaksh's review):
- 0054: NULL XP (not tallied yet) ranks below 0 XP, all NULLs share the last position; ordered.
- 0055: members = active and joined before 1 Nov; only non-empty groups get a row (not always
  three); deleted posts never count; replies count.
- 0056: unordered; same-moment scans → smaller scan_id first (gap `00:00:00`); AGE() is a trap.
- 0057: first-source attribution only (every-source is a trap); ties → lower signup_id; the
  `+tag` runs to the `@`; dots kept; added a `quiz` source.
- 0058: report moment 2026-07-01 00:00; window 2 Jan–2 Apr inclusive; NULL opt-in = not asked =
  not eligible; GB/IE or VIP; NULL suppression rows suppress nobody.
- 0059: N = 5; month by `promised_date`; on time = delivered on or before the promised date (any
  time that day), matching 0010/0027; undelivered June shipments count as late.
- 0060: season 2503; guest sessions (NULL player) ignored; mobile in other seasons doesn't count.
- 0061: handles case-insensitive, output lower case; a fall is a death, no kill, never an assist;
  rank by kills then assists (RANK); 7 traps (one over the usual 6).
- 0062: Q3 2025, cut-off 2025-10-02; ≥ 5 reports; exact 90% and exact 24 h / 72 h pass; open
  reports count as not quick and wait to the cut-off; ordered by the rounded percentage.
- 0063: `upper(trim())` on code and unit (so `mU/L` shows as `MU/L`); NULL matches NULL; one row
  per missing copy; can be empty. Some overlap in spirit with 0045 (different lesson).
- 0064: string tallies count, JSON null adds nothing; ties all shown; only totals > 0; no period.
- 0065: shift changes 07:00/15:00/23:00 from a one-row `report_period`; half-open stays; moves
  are back-to-back stays; zeros shown; no capacity column.

**Coverage after 10e** (E/M/H): aggregation 9/7/7 · anti-joins 1/1/1 · case-when 3/2/0 · cohorts
0/1/1 · ctes 1/4/7 · data-cleaning 2/2/1 · dates 3/11/5 · dedup 4/3/0 · filtering 4/1/0 · funnels
0/1/1 · gaps-islands 0/0/3 · having 1/2/1 · joins 3/7/1 · json 1/1/1 · lag-lead 1/3/1 · nulls
6/3/4 · percentiles 0/1/2 · pivoting 1/1/1 · ranking 1/4/4 · recursive-ctes 0/0/4 ·
running-totals 0/2/2 · self-joins 1/2/3 · set-ops 1/2/1 · strings 3/1/1 · subqueries 1/2/0 ·
window-functions 2/9/6. Domains 6–7 each. Thin for a later batch: Hard case-when, dedup,
subqueries, filtering; Easy running totals, percentiles, funnels/cohorts; Medium
gaps-islands (would repeat 0003's trick).

**Batch 10d judgment calls** (for Yaksh's review):
- 0041: JSON keys are camelCase (`latencyMs`); a latency sent as a JSON string counts as the
  number; JSON `null` and a missing key both mean untimed.
- 0042: depots with no shipments appear (zeros, NULL heaviest); an unweighed parcel counts but
  adds no weight; only `fragile: true` is fragile; the "compares jsonb as text" trap is caught
  through MAX.
- 0043: one test expects an empty result; a custom-mode match on a rotation map counts; the
  rotation is never empty.
- 0044: report year 2024; a gap of exactly 14 days counts; gaps in calendar days; one row per
  play day. Its `correlated-max` alt is quadratic (184 ms on the big test; drop it if gate 10
  ever trips).
- 0045: a blank quantity counts as 0 but still puts the item on that stock take; codes are not
  unique per sheet (lines summed); cleaning is `upper(trim(…))` only; one test expects an empty
  result.
- 0046: the `(untagged)` label; tags lower-cased; `orig_utm_campaign` and `utm_campaign_id` are
  the decoys.
- 0047: first event of each step only; the 7-day window runs from the first click, inclusive;
  always 2 rows; whole-minute timestamps. A `percentile_disc` answer fails only the smaller tests.
- 0048: UK numbers from the drama ranges only (none real); no `+44 (0)` form; one alt relies on
  the statement's guarantee of exactly 10 digits.
- 0049: deleting a post hides its whole subtree; an unshared original reports 0 and 0.
- 0050: real UK bank holidays 2021–2025 (England and Wales plus Scotland; confirm that's fine);
  every absence kind counts the same.
- 0051: refunds don't reduce spend; one-half customers excluded before the quartiles; only
  movers returned. Its `no-tie-breaker` trap is caught by sort order luck (as in 0008): if that
  ever changes, the build fails loudly rather than letting the trap pass silently.
- 0052: refunds left out; NULL for a month after the last data month, 0.0 for one inside it;
  money is integer pence; `month_0` is always 100.0.
- 0053: one unpriced item anywhere makes the bundle NULL; an empty bundle costs 0; a few item
  prices sit below the domain file's range.

**Coverage after 10d** (53 problems, E/M/H): filtering 4/0/0 · aggregation 8/6/4 · having 1/1/0 ·
joins 3/7/0 · self-joins 1/2/3 · anti-joins 1/1/1 · subqueries 1/2/0 · ctes 0/4/7 ·
recursive-ctes 0/0/4 · window-functions 0/9/6 · ranking 0/4/2 · running-totals 0/2/2 · lag-lead
0/3/1 · case-when 2/2/0 · nulls 6/1/1 · dates 2/9/4 · strings 3/0/0 · set-ops 1/1/0 · pivoting
1/1/1 · dedup 4/2/0 · gaps-islands 0/0/3 · cohorts 0/1/1 · funnels 0/1/1 · percentiles 0/1/2 ·
data-cleaning 2/1/0 · json 1/1/0. Domains: e-commerce, product-analytics, hr, finance, streaming
6 each; logistics, healthcare, marketing 5; gaming, social 4. Thinnest now (for 10e): having,
set-ops, json (2 each, none Hard); no Easy in ctes, window functions or ranking; no Medium/Hard
filtering or strings.

**Coverage, final launch set** (problems per category, E/M/H): filtering 4/0/0 · aggregation
6/3/2 · having 1/0/0 · joins 3/5/0 · self-joins 1/2/3 · anti-joins 1/0/1 · subqueries 1/1/0 ·
ctes 0/3/4 · recursive-ctes 0/0/2 · window-functions 0/7/6 · ranking 0/3/2 · running-totals
0/2/2 · lag-lead 0/2/1 · case-when 2/2/0 · nulls 5/0/0 · dates 2/7/3 · strings 1/0/0 · set-ops
1/0/0 · pivoting 1/1/0 · dedup 3/2/0 · gaps-islands 0/0/3 · cohorts 0/1/0 · funnels 0/1/0 ·
percentiles 0/1/1 · data-cleaning 1/0/0. Domains: e-commerce, product-analytics, hr, finance,
streaming 5 each; logistics, healthcare 4; marketing 3; gaming, social 2. Thin spots for
post-launch batches: strings, set-ops, having, cohorts, funnels (one problem each).

**Machine move:** Yaksh is leaving the current Mac in a few weeks. Everything needed to continue
is in this repo; see README → *Continue on a new machine*. Nothing lives outside the repo yet
(no keys, no local data).

---

## Log

### 2026-12-05: Chunk 9b, editor upgrades
- Tier 1 (all): `@codemirror/search` panel at the top, themed, sentence-case labels; `⌘⌥F`
  focuses Replace; `⌘D` / `⌘⇧L`; selection-match highlight; multiple cursors (Alt+click and
  ⌘/Ctrl+click, `⌘⌥↑/↓`); box selection on **Shift+Alt+drag** (VS Code's binding; Alt+drag would
  clash with Alt+click); drop cursor for drag-and-drop.
- Tier 2 (all): **Format** (`sql-formatter`, loaded on first use; icon + `⇧⌥F`; one undo; parse
  errors leave the text and say where). **Run selection** (button relabels; output says which
  lines and skips the example check; error lines mapped to the editor). **Hover** for tables,
  columns, functions. **Function completions** from `src/lib/editor/functions.ts` (~70, signature
  + one-line doc, numbered snippet fields; function names removed from the keyword list).
  **Shortcuts sheet** (`?`, `<dialog>`; data in `editor/shortcuts.ts`). **Click to insert** from
  schema cards.
- Tier 3: word wrap only (icon + `⌥Z`, `prefs.editorWrap`). Vim, coloured brackets, indent guides,
  live syntax check → PLAN backlog.
- Bugs caught on the way: CodeMirror reads a bare-number placeholder (`${0}`) as a field index, so
  COALESCE's Tab order was reversed (fields are now numbered explicitly); a `$effect.pre` reading
  state declared later threw a TDZ error in the built page (declarations moved up).
- Tests: `src/lib/editor/editor.test.ts` (12: hover, completions, snippets, formatter, key
  labels) and `e2e/editor-tools.spec.ts` (9: find/replace, ⌘D/⌘⇧L/Escape, cursors + Alt+click,
  format + undo + error, Run selection vs Submit, hover + snippet, click to insert, wrap persisted,
  sheet). E2e helpers now `focus()` the editor instead of clicking its middle (the wider
  suggestion list can cover it). 270 unit, 66 e2e green; editor specs green on
  `--repeat-each 3 --workers 2`. **With the default 6 workers and repeats, the local preview
  server ran out of steam** (connection refused, engine "network error"); not a test bug, but use
  `--workers 2` for repeat runs.

### 2026-12-05: Chunk 9, hints, solution, submissions, home, progress page
- Workspace left pane has five tabs (strip scrolls sideways when narrow). **Hints**: numbered
  cards, revealed one at a time, closed again on another problem. **Solution**: gated by "Try it
  yourself first? / Show solution" until solved, then opens directly; reference SQL with Copy to
  editor, the explanation, and "Other correct answers" from `alt/*.sql`. **Submissions**: count
  badge, expandable rows (verdict, k/N tests, ms, time ago) with Load into editor. Loading code
  shows a note and is one ⌘Z from the previous text.
- **Run / Submit** (Yaksh's request mid-chunk): the shortcut now sits inside each button as a key
  cap (`Run ⌘↵`, `Submit ⌘⇧↵`), buttons 36 px tall; the hint line beside them is gone.
- Static SQL colouring: `src/lib/sql-highlight.ts` (the editor's PostgreSQL parser, `syn-*`
  classes in base.css; keep its tag map in step with `SqlEditor.svelte`'s HighlightStyle).
  `SqlBlock.svelte` renders it; the build colours ```` ```sql ```` blocks in markdown the same way.
- Data: `DATA_VERSION` 3 adds `alternatives: [{ note, sql }]` (leading `--` lines = note).
- Store: `ProgressStore.reset()` erases progress, drafts and submissions after copying an export
  file to `sql-atlas:v1:progress:backup:<time>`; prefs survive. Unit test re-imports the backup.
- Home (`+page.ts` loads the index) and `/progress` use pure helpers in `src/lib/stats.ts`
  (`overall`, `byDifficulty`, `byCategory`, `nextUp`, `featured`, `recentActivity`, `timeAgo`;
  unit-tested). `Ring.svelte` draws the progress rings.
- Tests: `e2e/pages.spec.ts` (7: nav smoke of every page + 404, shortcut caps, hints, solution
  gate → copy → accepted → opens directly, submissions + load + undo, home continue/featured/
  topic link, progress rings/activity/typed reset). Two older e2e selectors made specific
  (`textbox` by name now that `/progress` has the reset box). 258 unit, 57 e2e, all green;
  new spec also green on `--repeat-each 3`. Light and dark screenshots checked.

### 2026-12-05: Filter fix, editor review (after chunk 8)
- Fixed: in the Category / Domain / Status filters, clicking an option's text (not its box)
  closed the panel and selected nothing. Pressing on non-focusable text fired `focusout` with no
  target, which closed the panel before the click landed. Now only focus moving to an element
  outside closes it (outside presses are already handled). Checkboxes get the pointer cursor
  too. E2e test (text, count, outside click, Tab out) fails without the fix.
- Yaksh reported a selection being erased by `(` (Edge, Grammarly on). Cause: after **Select All**
  over several lines the browser replaces every line itself, so CodeMirror's closeBrackets never
  sees a typed "(" (Chrome too; not Grammarly). Fixed in `SqlEditor.svelte`: bracket and quote
  keys wrap any non-empty selection from the keymap (`insertBracket`), and typed text over a
  selection that spans lines is replaced in the editor (`beforeinput`), which also fixes a stray
  empty line after Select All + a letter. Grammarly opt-out attributes on the editor. E2e test
  covers it; full suite green in Chrome (50), editor/list/progress specs green in Edge (27).
- Probed the editor against VS Code habits and wrote chunk 9b (find/replace, ⌘D, multi-cursor,
  box selection, format, run selection, hover info, shortcuts sheet, …). SQL formatter moved
  out of the backlog into it.

### 2026-12-05: Chunk 8, local progress store
- `src/lib/progress/`: `local.ts` (`createLocalStore`: namespaced keys, versioned blob, one key
  per draft and per submission history, last 20 submissions, `storage`-event sync, memory
  fallback when storage is blocked, quota failures last for the page, `persist()` when a problem
  becomes solved), `merge.ts` (pure: clean untrusted data, `migrate()` chain, merge rule,
  `readProgressFile`), `transfer.ts` (deflate-raw + base64url hash, format prefix `1`). The
  in-memory stub (`memory.ts`) is gone; `createMemoryStore` is the local store on a `MemoryStorage`.
- Interface grew: `recordSubmit(…, detail)`, `submissions(slug)`, `clearDraft(slug)`,
  `import(unknown)` (throws `ProgressFileError` with a readable message), `MergeReport` has
  `drafts` and `submissions`. ARCHITECTURE §7 updated with the as-built details.
- Never drops data: any load that repairs, migrates, discards or finds a newer build's blob first
  copies the raw text to `sql-atlas:v1:progress:backup:<time>`.
- UI: workspace restores the draft, saves 400 ms after typing and flushes on problem change /
  `pagehide`; Reset (back to starter) clears it; ✓ Solved / ◐ Attempted in the problem bar.
  List reads progress after mount (hydration-safe). `/progress` replaces the coming-soon stub
  with the note, totals and the three back-up cards; a transfer link asks before importing.
- Tests: `merge.test.ts` + `local.test.ts` (45; merge rule, migrations, backups, quota, blocked
  storage, cross-tab, export/import and transfer round trips). `e2e/progress.spec.ts` (9): solve →
  reload → solved (bar, list, Status filter, keys namespaced); wrong → attempted; draft restore,
  Reset clears it; draft typed within the debounce survives navigation; export → clear → import
  → restored (and a re-import says nothing new); foreign/non-JSON file refused; transfer link
  into a fresh context with confirm; damaged link; two tabs agree.
- Looked at `/progress`, the incoming-link panel and the bar badge in both themes; no console errors.

### 2026-12-05: Chunk 7, Submit, verdicts, diff
- `src/lib/verdict.ts` (+11 tests): `submitAll` (tests in order through an injected `run(i)`,
  first failure stops it, per-test states for the strip, a 70 ms beat between passes via
  `ms()`), `diffMarks`, `reasonHint` (row count, order, columns, too many rows; the row-count
  hints name ranking cutoffs too, since the ranking traps hit them).
- Grader: `Diff` gained `missingRows`/`extraRows` indexes and the value-mismatch reason gained
  `col` (compare tests updated).
- UI: `TestStrip.svelte`, `Verdict.svelte` (Accepted with drawn check + burst, Next problem;
  Wrong answer with test k of N, name, what it checks, reason, hint, side-by-side diff,
  "Show only differing rows", the failing test's input tables read back from the engine;
  Error with line/column and input; Time limit; engine failure). `ResultTable` gained `marks`,
  `markCell`, `numbered`, `onlyMarked` (symbols + colour, never colour only). Results pane has
  real Output / Test results tabs. Submit button and Mod-Shift-Enter are live.
- Fixed a layout bug the screenshots caught: grid items defaulted to `min-width: auto`, so a wide
  failure screen pushed the right pane past the window (Submit and the focus button off-screen).
  `minmax(0, 1fr)` columns on the right pane, the test panel, the verdict and the Run output;
  e2e test at 1024 px, confirmed failing without the fix.
- `e2e/submit.spec.ts`, 12 tests: reference + every alt accepted for each pilot; every trap of
  every pilot fails at the first test the build's matrix says (strip states, test name, checks,
  reason, both outputs, input tables); diff marks and the differing-only switch; order on an
  ordered problem; Accepted → Next; timeout on Submit then Accepted; tabs. A
  `data-submission` counter lets tests tell a new verdict from the previous one.
- `e2e/workspace.spec.ts`: the tab test's `getByRole('tabpanel')` is now scoped to the problem
  pane (the results pane has tabpanels too).
- Read every trap's verdict text (17 traps, all sensible) and looked at screenshots in both
  themes (accepted, wrong, wrong in focus mode, error, timeout, diff); no console errors.
- For chunk 11 polish: the results pane starts at 44% of the height, so a failure's diff and
  input need scrolling; consider growing it when a verdict arrives.

### 2026-12-05: Chunk 6, editor + Run
- Engine: `src/lib/engine/worker.ts` (module worker; reuses `session.ts`, so tests load and
  queries run exactly as in the build), `protocol.ts` (typed messages), `client.svelte.ts`
  (per-tab singleton: downloads the three engine files with progress, compiles once, queue,
  3 s deadline → terminate → reboot from the data dir → reload the problem). The first boot's
  data dir is gzipped into Cache Storage `sql-atlas:v1:engine`; a bad cached dump falls back to
  initdb. Details in ARCHITECTURE §3 "As built".
- Engine files come from Pages via Vite `?url` (`_app/immutable/assets/`); the temporary
  `engine-check/` CI step is gone. Raw sizes for the progress bar: `__ENGINE_BYTES__` define in
  `vite.config.ts` (Pages gzips, so Content-Length is useless). The worker bundle carries a
  second, never-fetched copy of the files (~16 MB on Pages; harmless).
- The engine starts only when the workspace shows: narrow/touch screens (desktop notice) never
  download it (e2e-checked).
- Editor: `SqlEditor.svelte` (CodeMirror 6; PostgreSQL; theme and highlighting from the CSS
  tokens, so theme switches need nothing; Mod-Enter Run, Mod-Shift-Enter wired for Submit;
  error line marked until the next edit). Completion = lang-sql's schema source (tables,
  `alias.` once FROM names it) + its keywords, skipped after a dot + every column unqualified.
  Built from parts instead of `sql()` to stop keywords after `o.`.
- Right pane: `EngineChip.svelte` (progress %, starting, ready "PostgreSQL 19", restarting,
  failed; `data-boot` = initdb/cache/restart for tests), font size A−/A+ (11–22 px,
  `prefs.editorFontSize`), two-step Reset, `RunOutput.svelte` (✓/✗ against the sample via
  `compare`, table, time; error with line/column; first-keyword message; timeout hint;
  engine failure). Drafts are chunk 8.
- `position.ts` (+5 tests): Postgres character offset → line/column, by code point.
- `e2e/editor.spec.ts`, 9 tests: correct vs trap query on 0001, error line/column, non-SELECT and
  a data-modifying CTE, runaway → timeout → restart from the in-tab dump → next run correct,
  completion (incl. alias), font size + Reset, next problem's tables load, data dir cached and
  the reload boots from it. Repeated 3× clean; the whole suite 3× clean.
- Fixed a race in `e2e/workspace.spec.ts`: `open()` now waits for the editor (hydration), since
  six parallel engine boots slowed hydration enough for a click to land on the prerendered
  button.
- Screenshots in both themes (loading, match, no match, error, completion, timeout) looked right;
  no console errors.
- Local only: `vite build` sometimes fails with EPERM copying into `build/` (sandbox +
  `com.apple.provenance`); a rerun works. CI is unaffected.

### 2026-12-05: Fix: problem list broke for browsers with a cached old index.json
- Yaksh saw "Browse problems" fail after the chunk 5 deploy. Cause: Pages serves `data/*.json`
  with `max-age=600`; a browser that visited before the deploy reused the cached version-1
  `index.json` on a client-side navigation, and the new code's `DATA_VERSION` check (now 2)
  threw a 500. Reproduced against the live site by serving a v1 copy.
- Fix: `load.ts` adds `?v=<build version>` (`version` from `$app/env`, Kit 3's name for
  `$app/environment`) to every data URL, so each deploy asks for fresh files. Prerendering
  ignores the query. Regression test in `e2e/problem-list.spec.ts`.
- Old tabs (old code, new data) were already covered: SvelteKit reloads when a navigation fails
  and `updated.check()` finds a new version.

### 2026-12-05: Chunk 5, workspace layout + left pane
- Build: columns carry `pk` and `ref` (from `pg_constraint`); new `sampleTables` (test 01's rows
  per table, insertion order, as text). `DATA_VERSION` 1 → 2. `load.ts` now has `loadProblem`.
- `/problems/[slug]`: problem bar (back, number, title, difficulty, prev/next by id), left pane
  with Description (category/domain tags linking to the filtered list, statement, a "how it's
  graded" box from `ordered`/`compareColumnNames`/test count, schema cards, example input,
  expected output, the sample's `checks`) and Tables (schema + all sample rows + CREATE TABLE).
  Hints, Solution and Submissions tabs are chunk 9.
- `Splitter.svelte` (pointer + keyboard, ARIA separator), `ResultTable.svelte`, `SchemaCard.svelte`
  (short type names via `shortType` in `src/lib/pgtypes.ts`), `DesktopNotice.svelte`,
  `prose.css`. Pane sizes and focus mode in `prefs.panes`.
- The layout drops the footer on the workspace and sizes `<main>` to the window (a `calc()` was
  1 px off: the header is 62 px plus a border). The site header goes full width there.
- Prerender still finds every problem by crawling (list rows and prev/next); no `entries()`.
- Checked every pilot at 1920/1440/1024 in both themes (no page overflow, no console errors)
  and the notice at 800; looked at the screenshots. 11 new Playwright tests in
  `e2e/workspace.spec.ts`; the whole suite passed 4× repeated.
- Two a11y lints silenced with reasons (focusable separator; focusable scroll region).

### 2026-12-05: Chunk 4, problem list + filters
- `src/lib/filters.ts` (pure): URL query parse/serialise (unknown values dropped, taxonomy
  order, defaults omitted), filtering (AND across, OR within, categories any/all), search
  (title, slug, `12`/`0012`/`#12`, category names; every term must match), sorts, facet counts,
  `pickRandom` (unsolved first), solved summary. 35 tests in `filters.test.ts`.
- Facet counts: OR facets ignore their own picks (picking Easy doesn't zero Medium); categories
  in *all* mode count picked + this one. Written into PRODUCT.md.
- Progress interface in `src/lib/progress/` (`types.ts`, in-memory `memory.ts`, singleton in
  `index.ts`). Chunk 8 swaps the store; the stub's `import()` throws.
- `/problems` loads `index.json` via `loadIndex()` (`src/lib/problems/load.ts`, universal load;
  prerender inlines the response). The query is read only after hydration (`data-ready` on the
  section marks that); a bare `/problems/` restores `prefs.lastFilters`. Rows: CSS stagger on
  first paint, then `flip` + fade on change; JS transitions go through `ms()` in
  `src/lib/motion.ts` (reduced-motion → 0). `/` focuses search. `MultiSelect.svelte` is the
  dropdown (search, counts, Clear, Escape/outside click close).
- Kit 3 API notes: `goto(url, { replace: true, reset: false })` (no `keepFocus`/`noScroll`/
  `replaceState`); `asset('data/index.json')` takes no leading slash and is typed from `static/`,
  so `npm run check` needs `build:problems` run first; `page.url.searchParams` is read-only.
- Added a Domain column (not in the PRODUCT sketch; documented there).
- `/problems/[slug]` placeholder (title + difficulty) so the prerender crawl has targets.
- Playwright 1.65.2 (`@playwright/test`, exact), `playwright.config.ts`, `e2e/problem-list.spec.ts`:
  Medium + Hard + Joins survives reload, bare `/problems` restores filters, search/empty
  state/Clear all, sort + Match all, Random, unknown query values. Expectations read from
  `index.json`. 30/30 across `--repeat-each 5`. CI step added before *Build site*;
  **not yet run on GitHub** (first push will show whether the runner's Chrome is found).
- Locally, Playwright's trace writer hits EPERM inside Claude's sandbox; run with `--trace off`
  there. Not a code problem.
- Screenshots (light/dark: list, open category dropdown, empty state) looked right; no console
  errors.
- Ran on Opus 5.5 (session model), not the planned Sonnet.

### 2026-12-05: Chunk 3 finished: live
- Yaksh enabled Pages; re-run deployed. Live check (headless Chrome against the real URL): all
  pages 200, unknown path 404 with the themed page, both OS themes right before hydration, fonts,
  toggle + persistence, client nav. `/about` (no slash) 301s to `/about/`, as expected.
- Compression: Pages gzips `pglite.wasm` (9.47 → 3.42 MB) and `pglite.data` (6.30 → 1.85 MB);
  no brotli; `max-age=600`. Recorded in ARCHITECTURE §8 with a recommendation to serve the engine
  from Pages in chunk 6 (jsDelivr stays the fallback).

### 2026-12-05: Chunk 3, app skeleton, theme, deploy (built)
- Config: `adapter({ fallback: '404.html' })`, `paths.base` from `BASE_PATH` (validated),
  `trailingSlash = 'always'` in `+layout.ts`. Kit 3's `resolve()` rejects trailing-slash paths
  and emits relative hrefs while prerendering, so links are `` `${resolve('/x')}/` `` and the
  nav's active state compares `page.route.id`. `#lib/*` imports of `.svelte.ts` need the
  `.js` extension (`#lib/theme.svelte.js`).
- Tokens in `src/lib/styles/tokens.css`; `tokens.test.ts` parses it and checks 70 contrast pairs
  plus the easy-vs-accent hue gap. Needed changes: easy darkened to pass on its pill background,
  light comment colour darkened. Syntax colours follow ML Atlas (keywords purple); DESIGN.md
  updated.
- Fonts self-hosted via `@fontsource-variable/*` 5.3.0 (exact). Theme toggle grows the new
  theme as a circle (View Transitions), follows the OS until chosen, stored in
  `sql-atlas:v1:prefs`; `prefs.test.ts` checks `app.html` reads the same key.
- Verified in headless Chrome against `vite preview` with `/sql-atlas`: every page 200 (404 page
  404) in both OS themes with the right `data-theme` before hydration, fonts loaded, toggle
  persists across reload, client nav, no console errors. Screenshots looked right.
- Workflow `.github/workflows/deploy.yml` (checkout v7, setup-node v7 on Node 24,
  upload-pages-artifact v5, deploy-pages v5). The first run's deploy job fails until Pages is
  enabled.
- Ran on Opus 5.5 (session model), not the planned Sonnet.
- No Prettier config in the repo (default Prettier disagrees with `sv`'s tabs/single quotes); left
  unformatted rather than guess. Add a `.prettierrc` if formatting matters.

### 2026-12-05: Chunk 2, problem format, build pipeline, grader
- Scaffolded with `sv create` (minimal, TS, Vitest). Kit 3 has no `svelte.config.js`: config is
  in `vite.config.ts`. TypeScript kept at 6 (what `sv` picks), not 7.
- `src/lib/engine/session.ts`: start params, UTC session, text parsers, read-only cursor, error
  positions, the first-keyword check. The build uses it now; the chunk 6 worker must use it too.
- `src/lib/grader/compare.ts` (44 tests). The tests found and fixed two bugs: Infinity matched
  -Infinity, and a `real` answer failed against float8 (fix: tolerance at least 1e-6 for
  float4). Rules are in ARCHITECTURE §5.
- `tools/build-problems.ts`: all 9 gates plus file checks. Enum types are per schema, so the
  determinism gate reverses rows **in place** (temp table, DELETE, re-insert, FK triggers off).
  `--matrix` prints which tests catch each trap.
- Pilots: 0001 easy (delivered revenue by payment method), 0002 medium (top-two products per
  category, DENSE_RANK), 0003 hard (longest activity streak, ordered, with a generated 2,000-event
  test). Every trap is caught by a hidden test, not only the sample. Domains so far: e-commerce,
  product-analytics.
- Broken fixtures in `tools/fixtures/broken/` (passing trap, erroring trap, wrong alt, ambiguous
  ORDER BY, too few tests, bad front matter, empty sample, identical tests); asserted in
  `tools/build-problems.test.ts`.

### 2026-12-05: Scoping
- Wrote the plan and spec from Yaksh's brief. Engine choice (PGlite) and framework (SvelteKit)
  are proposals; chunk 1 and chunk 3 confirm them.
- Checked npm on 2026-12-05: `@electric-sql/pglite` 0.6.1, `svelte` 5.60, `@sveltejs/kit` 3.5,
  `@codemirror/lang-sql` 6.10. Re-check versions when scaffolding.

### 2026-12-05: Chunk 0
- Named **SQL Atlas**; folder renamed from `sql-challenges`; licences added; PostgreSQL-only
  confirmed; first commit pushed to GitHub.

### 2026-12-05: Chunk 1, engine spike
- Measured in Node and headless Chrome (throttled network and CPU): load size and time,
  isolation strategies, runaway queries, read-only attacks, multi-statement, types, parity,
  memory. Report: `docs/spikes/engine.md`; ARCHITECTURE §3 now Decided.
- Gotchas found: CDP CPU throttling doesn't reach Web Workers (benchmark on the main thread);
  `initialMemory` < 128 MB hangs PGlite; `startParams` replaces PGlite's defaults.
