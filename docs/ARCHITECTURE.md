# Architecture

Status of each decision: **Decided** (don't relitigate without a reason), **Proposed** (confirm in
the chunk named), **Open** (needs Yaksh).

## 1. Overview

```
repo
├── problems/<NNNN-slug>/          authored content (markdown + SQL); _taxonomy.yaml, _domains/
├── tools/build-problems.ts        Node: validate → run in PGlite → compute expected → quality gates
├── tools/fixtures/broken/         deliberately broken problems that prove each gate fires
├── static/data/                   compiled JSON (index.json, problems/<slug>.json), git-ignored
├── src/lib/engine/session.ts      engine rules shared by build and worker (worker itself: chunk 6)
├── src/lib/grader/compare.ts      result comparison (pure TS, shared by build and browser)
├── src/lib/problems/types.ts      shape of the compiled JSON
├── src/lib/progress/              ProgressStore interface + LocalProgressStore
└── src/routes/                    SvelteKit pages, all prerendered
```

At **build time**, Node loads every problem, runs the reference solution against every test
dataset in PGlite, stores the expected result, and fails the build on any quality-gate breach.
At **run time**, the browser loads PGlite in a Web Worker, loads a test dataset, runs the user's
query, and compares with the stored expected result. No server anywhere.

## 2. Front end: Decided (built in chunk 3)

- **SvelteKit 3 with `adapter-static`**, TypeScript, `prerender = true` and
  `trailingSlash = 'always'` everywhere (each route is `<route>/index.html`, which Pages serves at
  `<route>/` with no redirect). Each problem gets its own HTML page (shareable links, search-engine
  friendly). The only fallback is `404.html` (absolute asset paths), which Pages serves for unknown
  paths; it boots the client router and shows `+error.svelte`.
- Kit 3 keeps its config in `vite.config.ts` (no `svelte.config.js`). Links use `resolve()` from
  `$app/paths` plus a trailing slash; it emits relative hrefs when prerendering, so compare
  `page.route.id`, not hrefs, for active states.
- Why Svelte over React: small runtime, built-in transitions and animation (the site should feel
  lively, like ML Atlas), simple stores for state. Why not ML Atlas's no-build vanilla JS: this site
  needs a build anyway (problem compilation, WASM bundling), and the workspace has a lot of
  interacting state (editor, panes, runs, progress).
- `paths.base` from `BASE_PATH` (CI sets `/sql-atlas`; empty locally and on a custom domain
  later).
- Editor: **CodeMirror 6** + `@codemirror/lang-sql` with `PostgreSQL` dialect and a per-problem
  `schema` object for autocomplete. Monaco is heavier and worse on mobile.
- Split panes: a small hand-written splitter (pointer events + keyboard arrows), not a library.

## 3. SQL engine: Decided (chunk 1 spike, 2026-12-05)

**PGlite** (`@electric-sql/pglite`, pinned to an exact version; 0.6.1 = PostgreSQL 19.0). Numbers
and reasoning: `docs/spikes/engine.md`. DuckDB-WASM and sql.js were not needed.

**Engine design (build in chunk 6):**
- One **hand-rolled module worker** per tab running plain `PGlite` (not `PGliteWorker`, which
  shares a database across tabs). Never a second standby engine: ~400 MB each.
- Start with PGlite's default `startParams` **plus** `-c shared_buffers=16MB -c max_connections=5`
  (passing `startParams` replaces the defaults, so include them). Don't set `initialMemory`
  (below 128 MB it hangs).
- After start: `SET TimeZone='UTC'; SET DateStyle='ISO, YMD'; SET IntervalStyle='postgres'`, and
  an identity parser for every `pg_type` OID, so **every value arrives as Postgres text**.
- First boot runs `initdb`; immediately after, the worker dumps its clean data directory
  (`dumpDataDir`) **before** loading any test. Restarts and later visits boot from it with
  `loadDataDir` (~170 ms instead of ~0.7–1.2 s). Stored gzipped in Cache Storage keyed by the
  exact PGlite version.
- On opening a problem: load every test dataset into its own schema `t0…tN` (≈ 35 ms for 8).
- **Per test**: `BEGIN READ ONLY; SET LOCAL search_path TO tN;`
  `DECLARE user_q NO SCROLL CURSOR FOR <user sql>; FETCH FORWARD 10001 FROM user_q;` then
  `ROLLBACK`. This gives: one statement only, SELECT/WITH/VALUES only, nothing can modify data,
  the user's ORDER BY kept, at most 10,001 rows read.
- Before running, check the first keyword (after comments): not `SELECT`/`WITH`/`VALUES`/
  `TABLE`/`(` → "Only SELECT queries are graded". Empty → "Write a query first".
- Error positions: subtract the cursor prefix length before showing line and column.
- **Timeouts**: `statement_timeout` does not work in WASM. The main thread gives each Run/Submit
  a deadline (start at 3 s per test), then `terminate()`s the worker and boots a new one from
  the dumped data dir (~0.3 s). The UI stays responsive throughout.
- Speed: Run ≈ 1 ms, 8-test Submit ≈ 10–20 ms on a fast laptop, ≈ 60–80 ms at 6× slower CPU.
- Download ≈ 5.5 MB gzip / 3.9 MB brotli, cached. Start it as soon as a problem page opens.
- Node (build) and browser produce byte-identical results with this setup.

**As built (chunk 6, 2026-12-05):**
- `src/lib/engine/worker.ts` (module worker) imports `session.ts`, so it loads tests
  (`loadSchema(tN, schemaSql, setupSql)`) and runs queries (`runInSchema`) exactly as the build
  does. Messages are typed in `protocol.ts`.
- `src/lib/engine/client.svelte.ts` is the main-thread service, a per-tab singleton that survives
  client-side navigation. It downloads `pglite.wasm`, `pglite.data` and `initdb.wasm` itself
  (Vite `?url` imports, served from Pages under `_app/immutable/assets/`) to show progress. Pages
  gzips them, so the raw sizes for the progress bar come from the installed package at build
  time (`__ENGINE_BYTES__` in `vite.config.ts`). It compiles both modules once and passes them,
  with the data bundle, to every worker it starts.
- Data dir: the first worker dumps it uncompressed; the client keeps it for restarts, gzips it
  with `CompressionStream` and stores it in Cache Storage `sql-atlas:v1:engine` under a synthetic
  key `/sql-atlas-engine/datadir-pglite-<version>.tar.gz` (other versions are deleted). If a
  cached dump fails to boot, it is dropped and the worker runs initdb.
- Requests are queued one at a time. Only `run` has a deadline (3 s; Submit's second run of a
  slow test uses `SLOW_CHECK_MS`, 20 s, §5). `engine.stop()` kills the worker on demand (the
  Stop button during that second run) and the request ends as a `stopped` timeout. On timeout or a worker
  crash, the client terminates the worker and boots a replacement right away, then reloads the
  current problem's tests. The chip's `data-boot` attribute says how the engine started
  (`initdb` / `cache` / `restart`); the e2e tests check it.
- **Custom tests (chunk 12b, 2026-12-06)**: a `custom` message loads schema `tcustom` from the
  problem's `schemaSql` plus the solver's rows (`loadCustomSchema` in `session.ts`, one `exec`,
  so a bad row leaves nothing half-loaded; error positions point into the rows). The rows must
  pass `checkTestInput` (`src/lib/custom-test.ts`): only `INSERT INTO <problem table> [(cols)]
  VALUES (…)` with plain values (numbers, strings, NULL, DEFAULT, booleans, typed literals and
  `::` casts; no function calls, subqueries or other statements). The client checks before
  sending and the worker checks again. `engine.runCustom(sql, rows, reference)` loads the rows
  only when they changed (and again after any restart or problem change), runs the user's query,
  then the reference solution, each with the usual 3 s deadline, in `tcustom`. Loading a new
  problem drops `tcustom`.
- **Check as you type (chunk 12f, 2026-12-10)**: a `check` message runs `checkInSchema` in
  `session.ts`: `BEGIN READ ONLY; SET LOCAL search_path TO t0`, PGlite's `describeQuery` (the
  extended protocol's Parse + Describe, so Postgres parses, resolves names and types, and never
  executes: `pg_sleep` and endless recursive CTEs return at once), then `ROLLBACK`. ≈ 1–3 ms.
  The first error comes back as data, its position already in the user's text (no cursor
  prefix). `engine.check(sql, slug)` is **not queued**: it returns null (skipped) unless the
  engine is ready, has no queued job or pending request, and holds that problem's tests, so it
  can never hold up a Run or Submit. Empty editors aren't checked; a query that parses but fails
  `checkQueryShape` gets that message at `queryStart(sql)`. The page re-checks once the engine
  is ready and idle (`engine.whenIdle()`), since checks made while it booted were skipped. The
  editor side is `src/lib/editor/check.ts` (`@codemirror/lint`, 750 ms after the last edit).
- **Explain this error (chunk 12h)**: `src/lib/errors/explain.ts` is an ordered list of rules
  (SQLSTATE + a message pattern + sample queries); `explainError(err, { sql, tables })` returns
  the first rule's `{ id, meaning, fix }` or null. Rules read names from the message, positions
  from the SQL (a small tokenizer: the token Postgres pointed at and the ones before it) and the
  problem's tables (edit distance for "did you mean"). Run and Submit errors carry `code` and
  the raw `position`; the check's result carries `code`. The page computes the help (it has the
  SQL that ran and `p.tables`); the editor tooltip renders it with `renderMessage`.
  `explain.test.ts` runs every rule's samples in PGlite, through the cursor and through
  `checkInSchema`, and asserts the rule still matches, so an engine upgrade that rewords a
  message fails a test.
- The worker bundle also gets its own copies of the engine files (PGlite's `new URL(…)`
  references), ≈ 16 MB extra on Pages. Browsers never download them, because the client passes
  the compiled modules in.

## 4. Problem format: Decided (built in chunk 2)

```
problems/0004-second-highest-order/
├── problem.md         front matter + statement (markdown)
├── schema.sql         CREATE TABLE statements only (types, PKs)
├── tests/
│   ├── 01-sample.sql  INSERTs; test 01 is always the visible sample
│   ├── 02-ties.sql    each file starts with:  -- name: …   -- checks: …
│   ├── 09-large.gen.ts  optional generated data: exports name, checks, default () => SQL
│   └── …
├── solution.sql       reference solution
├── alt/*.sql          other correct solutions (each must pass every test)
├── traps/*.sql        realistic wrong answers (each must FAIL at least one test)
├── explanation.md     shown on the Solution tab
└── starter.sql        optional; default "-- Write your query here"
```

`problem.md` front matter:

```yaml
id: 4
slug: second-highest-order
title: Second-highest order value per customer
difficulty: medium            # easy | medium | hard
categories: [window-functions, ranking, nulls]
domain: e-commerce
ordered: false                # true when the statement demands an ORDER BY
compare_column_names: false   # true when column names are part of the answer
float_tolerance: 1e-6         # optional
sample_may_be_empty: false    # optional; only for problems about empty results
hints:
  - Rank each customer's orders by amount.
  - What should happen when two orders tie for the highest amount?
added: 2026-12-20
```

Large test datasets (performance or "your join fans out" checks) may be **generated** by a
seeded script (`tests/09-large.gen.ts`, using `tools/lib/rng.ts`) instead of hand-written
INSERTs. Keep them to a few thousand rows: the SQL ships to the browser (pilot 0003's 2,000
events ≈ 180 KB raw, 38 KB gzipped).

Build output (`npm run build:problems` → `static/data/`, typed in `src/lib/problems/types.ts`):
`problems/<slug>.json` = `{ dataVersion, meta, statementHtml, schemaSql, tables (for the schema
pane and autocomplete; each column has `type`, and `pk` / `ref: "table.column"` for keys),
sampleTables (test 01's rows per table, as text, so the Description and Tables tabs render
before the engine loads), starter, tests: [{ id, name, checks, setupSql, expected: { columns:
[{name, type OID}], rows: text[][] } }], solution, explanationHtml, alternatives: [{ note, sql }]
}` (each `alt/*.sql`, its leading `--` comment lines as the note), plus `index.json` (meta of
every problem, the taxonomy, the engine version, and `plans`: the study plans from
`problems/_plans.yaml`, `{ slug, title, blurb, sections: [{ title | null, problems: slug[] }] }`)
for the list, plan and home pages. `DATA_VERSION` is 4 since chunk 12e (2 in chunk 5 added keys
and `sampleTables`; 3 added `alternatives`; 4 added `plans`); the site refuses files of another version. Pages load
both through `src/lib/problems/load.ts`. Hidden tests ship to the
browser too (see §6). `--check` validates without writing; `--matrix` prints which tests catch
each trap.

## 5. Grading: Decided (built and unit-tested in chunk 2; rules reviewed on Opus)

The grader is a pure function `compare(user, expected, opts) → { pass, reason, diff }`, shared by
the build script and the browser.

1. **Columns**: counts must match. Names ignored unless `compare_column_names` (then
   case-insensitive).
2. **Values** arrive as Postgres text plus the column's type OID (§3) and are normalised by
   OID, using both sides' column types: integer, numeric and float types compared numerically
   from the text (`2` = `2.0` = `2.000`; exact decimal comparison for int/bigint/numeric, so
   big integers never lose precision); a tolerance for floats, and for numeric when the problem
   sets `float_tolerance`. Tolerance test: `|a − b| ≤ tol × max(1, |a|, |b|)` (absolute near
   zero, relative for large values); default `1e-9`, at least `1e-6` when either side is `real`
   (float4 keeps ~7 digits). NaN equals NaN; infinities only equal themselves. A number against
   a text column compares as text. Booleans `t`/`f`, dates, timestamps (UTC), intervals and
   everything else as exact text (case and whitespace count); `NULL` equals only `NULL`.
3. **Rows**: compared as a multiset when `ordered: false` (sort and merge; float columns sort
   last so tolerance only decides between rows that agree on every exact cell); in sequence when
   `ordered: true`. The diff lists missing and extra rows (at most 50 each).
4. **Reason** in plain words for the first difference: wrong column count, wrong row count,
   missing rows, extra rows, value mismatch (row, column), wrong order.
5. Limits: the cursor fetches at most 10,001 rows; more than 10,000 fails as "too many rows".
   Per-test deadline 3 s, enforced by killing the worker (§3).
6. **Slow but correct** (chunk 12d): on Submit, a test past 3 s is run once more with 20 s
   (`recheck` in `submitAll`; the strip shows it as *checking*, with a Stop button). Right output
   then: the test is marked *slow* and the remaining tests still run; if all pass, the verdict
   is `slow`, "Correct, but too slow", listing each slow test and its time. It is stored as a
   submission with verdict `slow` and does **not** solve the problem. Wrong output or an error
   on the second run is reported as usual (a wrong answer beats slowness); past 20 s, or
   stopped, it is a timeout that says so. Run and custom tests keep the plain 3 s limit.

**Run** = sample test only. **Submit** = all tests, stop at the first failure (LeetCode style),
report `k/N passed`.

*As built (chunk 7):* `src/lib/verdict.ts` holds `submitAll` (runs tests in order through an
injected `run(i)`, stops at the first failure, reports per-test states) and `diffMarks` (which
rows to mark on each side). The diff carries `missingRows` / `extraRows` indexes and a
value mismatch carries `col`, so the UI marks rows without matching them again. The e2e suite
checks that the browser stops at the same first failing test as the build's trap matrix
(`buildProblems().summaries[].catches`), for every trap of every pilot.

## 6. Honest limits of a static site

- Hidden tests and solutions are in the public repo and the shipped JSON. Anyone determined can
  read them. Fine for a practice site with no leaderboard. If a leaderboard or certificates ever
  happen, grading has to move to a server (Phase 3, not planned).
- "Runtime" shown is browser time, useful only as a rough signal; no percentile rankings.

## 7. Progress storage (no sign-in): Decided (built in chunk 8)

All access goes through one interface so cloud sync can slot in later:

```ts
interface ProgressStore {
  get(slug): ProblemProgress | undefined
  all(): Record<string, ProblemProgress>
  recordRun(slug, code): void
  recordSubmit(slug, code, verdict, detail?): void  // sets attempted / solved; adds to history
  submissions(slug): Submission[]              // newest first, last 20
  saveDraft(slug, code): void                  // debounced by caller
  clearDraft(slug): void                       // editor back to the starter code
  getDraft(slug): string | undefined
  export(): ProgressFile
  import(file: unknown): MergeReport           // validates; throws ProgressFileError
  customTests(slug): CustomTest[]              // the solver's own test rows (chunk 12b)
  saveCustomTest(slug, { name, input }): boolean
  deleteCustomTest(slug, name): void
  isBookmarked(slug): boolean                  // bookmarks and notes (chunk 12i)
  bookmarks(): Record<slug, savedAt>
  setBookmark(slug, on): boolean
  note(slug): string                           // '' when none
  notedSlugs(): string[]
  saveNote(slug, text): boolean                // debounced by caller; '' clears; ≤ 5,000 chars
  activity(): Record<day, { runs, submits, solved }>  // per local day (chunk 12j)
  reset(): void                                // erases progress, drafts, submissions, custom tests, bookmarks, notes, activity (backup first)
  subscribe(cb): Unsubscribe                   // UI reactivity + cross-tab sync
}
```

- **Where**: `localStorage` (synchronous, plenty for this: a few KB per problem). Keys
  namespaced and versioned: `sql-atlas:v1:progress` (statuses, timestamps, counters),
  `sql-atlas:v1:draft:<slug>` (one key per draft so typing doesn't rewrite the whole blob),
  `sql-atlas:v1:subs:<slug>` (last 20 submissions), `sql-atlas:v1:custom:<slug>` (custom tests,
  `[{ name, input, savedAt }]`, at most 10, each at most 512 KB so a copied generated test fits;
  the page uses one, named "Custom test"), `sql-atlas:v1:bookmarks` (`{ slug: { on, at } }`;
  a removed bookmark stays as `on: false` with its time, so an import of an older file can't
  bring it back), `sql-atlas:v1:note:<slug>` (`{ text, savedAt }`, plain text ≤ 5,000 chars; a
  cleared note stays as empty text, for the same reason),
  `sql-atlas:v1:activity` (chunk 12j: `{ "2026-12-10": { runs, submits, solved } }`, keyed on the
  browser's **local** date when the event happened; `solved` = problems solved for the first
  time that day; written by `recordRun` / `recordSubmit`; read fresh on each call. When the key
  is missing it's back-filled from what progress holds (kept submissions, `firstSolvedAt`, a
  last attempt that wasn't a kept submission counts as a Run) and saved if that found anything;
  counts beyond the 20 kept submissions can't be dated. Reset leaves `{}`. Pure rules in
  `progress/activity.ts`; streaks and the grid in `stats.ts`, with day arithmetic in UTC on the
  keys so DST days stay one day),
  `sql-atlas:v1:prefs` (theme, pane sizes, font size, wrap, last filters, and the editor
  settings `editorCheck`, `editorBrackets`, `editorGuides`, `editorVim`; `prefs.ts`
  `editorSettings` fills in the defaults).
- **As built (chunk 8)**: interface `src/lib/progress/types.ts`; pages import the one store from
  `src/lib/progress/index.ts` = `createLocalStore` (`local.ts`). Pure rules (cleaning untrusted
  data, migrations, merge) are in `merge.ts`; transfer links in `transfer.ts`. The progress blob
  is `{ version, progress }`; drafts are `{ code, savedAt }`. Without usable storage (blocked,
  prerendering) the store runs on an in-memory `Storage`; a refused write (quota) lasts for the
  page. Pages read progress only after mount, so prerendered HTML and hydration agree. Never
  rename the prefix after launch; it would orphan everyone's progress.
- **Why namespacing matters**: `yaksh-patel.github.io/sql-atlas` shares an origin, and so a
  `localStorage`, with the personal site and ML Atlas.
- **Cross-tab**: listen to the `storage` event so two open tabs agree (the progress cache is
  dropped on a change to `sql-atlas:v1:progress`, the bookmarks cache on `sql-atlas:v1:bookmarks`; any `sql-atlas:v1:` change notifies subscribers).
- **Drafts**: the workspace saves 400 ms after the last keystroke, and flushes at once on leaving
  the problem or the page (`pagehide`). Back at the starter code (e.g. Reset) clears the draft.
- **Export / import / transfer**: `/progress` downloads `sql-atlas-progress-YYYY-MM-DD.json`
  (progress, drafts, submissions, custom tests, bookmarks, notes), imports a file (merge + report; ≤ 5 MB; bad entries skipped,
  not fatal), and copies a transfer link `<site>/progress/#import=1<base64url(deflate-raw(JSON))>`
  (progress + drafts + bookmarks + activity, no history, custom tests or notes; ~0.5 KB for one problem). Custom tests were
  added to the file after launch as an optional `customTests` field, without a version bump:
  older files lack it, and older builds ignore it. Merge: by name, the newer `savedAt` wins. Bookmarks and notes (chunk 12i) were added the same way (`bookmarks`, `notes`); per problem the newer change wins, removals included. The activity log (chunk 12j, `activity`) too: per day, the larger of each count (so events seen on both sides aren't doubled); a file without it is back-filled from its own history on import. Transfer links carry it. Opening a link drops the hash at once
  and asks before importing. The leading `1` is the link format. Chunk 13 forwards to this URL.
- **Durability**: `navigator.storage.persist()` is called when a problem becomes solved (unless
  already persisted), except in Firefox, where it would show a permission prompt with no context (dropped in chunk 11). Chrome decides silently. Safari can delete script-written storage for a site not visited in 7 days (installed
  home-screen web apps are exempt), which is why export/import and the transfer link exist.
- **ProblemProgress**: `{ status: 'attempted'|'solved', firstSolvedAt?, lastAttemptAt,
  runs, submits, bestCode? }`.
- **Merge rule** (used by import now and by sync later): solved beats attempted; earliest
  `firstSolvedAt`; latest `lastAttemptAt`; counters take the max; drafts keep the newer one.
- **Merge, as built**: best code comes from the side that attempted more recently; submission
  histories union by (time, code) and keep the newest 20. The report counts problems added /
  updated / unchanged, drafts taken and submissions added.
- **Schema migrations**: a `version` field and `migrate()` (a `MIGRATIONS[n]: vn → vn+1` chain,
  none yet). Never silently drop data: when a load had to repair, migrate or discard anything, or
  found a newer build's data, the raw text is first copied to `sql-atlas:v1:progress:backup:<time>`
  and the cleaned version written back. Imported files from a newer version are refused.

## 8. Deploy: Decided (built in chunk 3)

- Public repo `Yaksh-Patel/sql-atlas` → `.github/workflows/deploy.yml` on every push (jobs since
  chunk 20): `build` (`npm ci`, `build:problems` with the quality gates and `--traps-json`,
  `build:site` with `BASE_PATH=/sql-atlas`, once) → `unit` (`npm test`, `npm run check`) and
  `e2e` (8 Playwright runners serving that same build, `E2E_PREBUILT=1`) in parallel → `deploy`
  on `main` only (`build/` via `actions/deploy-pages`), after all of them pass.
- **E2E split (chunk 21b):** not Playwright's `--shard`, which cuts the tests by count in file
  order and so put the slow `submit.spec.ts` tests together (runners took 83–362 s). Each runner
  runs `tools/e2e-shard.ts pick N/8`, which weighs every test by its time in
  `e2e/durations.json`, deals them out heaviest first to the least-loaded runner, writes that
  runner's `--test-list` and checks Playwright picks exactly those tests. A test missing from
  the record weighs its file's median. After adding many tests, re-record from a full local run built
  the way CI builds (`npm run build:problems -- --traps-json t.json`, then `BASE_PATH=/sql-atlas npm
  run build:site`): `E2E_PREBUILT=1 E2E_TRAPS_JSON=t.json PLAYWRIGHT_JSON_OUTPUT_NAME=report.json
  npx playwright test --reporter=json` (without `E2E_TRAPS_JSON` the first trap tests rebuild every
  problem and record ~40 s too long), then
  `npx tsx tools/e2e-shard.ts record report.json` (`plan 8` prints the split).
  Locally `npm run build` runs `build:problems` then `build:site`.
- `build:site` = `build:seo` then `vite build`. `build:seo` (`tools/build-seo.ts`) reads
  `static/data/index.json` and writes `static/og/<slug>.png` + `og/site.png` (1200×630 Open
  Graph cards: satori + resvg, fonts from the static `@fontsource/*` .woff files, ~4 s for 41)
  and `static/sitemap.xml` (home, list, plans, about, every plan and every problem); all gitignored. Absolute URLs (canonical, `og:*`, sitemap) are
  `SITE_ORIGIN` in `src/lib/site.ts` + `BASE_PATH`: the domain move (§9) changes that one
  constant. `PageMeta.svelte` writes every page's head tags; `/progress/` and errors are noindex.
- Live at `https://yaksh-patel.github.io/sql-atlas/` until the domain move.
- **Engine files** (`pglite.wasm`, `pglite.data`, `initdb.wasm`): **checked on the first deploy
  (2026-12-05): GitHub Pages gzips both**, but never sends brotli, and caches for 10 minutes
  (`max-age=600`, then revalidates).

  | File | Raw | Pages (gzip) | jsDelivr (brotli, from the spike) |
  |---|---|---|---|
  | `pglite.wasm` (`application/wasm`) | 9.47 MB | 3.42 MB | 3.0 MB |
  | `pglite.data` (`application/octet-stream`) | 6.30 MB | 1.85 MB | 1.7 MB |

  Either host works. **Decided 2026-12-05 (Yaksh): serve them from Pages** (same origin: no
  third-party dependency, no CORS in the worker, one version source). jsDelivr would save about
  0.6 MB on a first visit and skip the 10-minute revalidation, but chunk 6 caches the engine in
  Cache Storage anyway (§3), which removes most of that difference. jsDelivr
  (`cdn.jsdelivr.net/npm/@electric-sql/pglite@<exact version>/dist/`) stays the fallback.
- PRs and branches run the same checks without deploying; a deploy on `main` is never cancelled.
- Note: the `gh` CLI on the old machine was logged into a work account. Use the personal account
  for this repo (or the GitHub web UI) on the new machine.

## 9. Phase 2: custom domain (Decided 2026-12-05: launch on github.io, migrate later)

Yaksh is launching on github.io and accepts the migration work below. Plan on **option 2**.

**Gotcha:** progress is per origin. Moving from `yaksh-patel.github.io` to `example.com` leaves
every visitor's progress behind on the old origin. Also, once a custom domain is set on a GitHub
Pages repo, GitHub redirects the old github.io path to it server-side, so no script on the old
origin can run to hand the data over. (Verify the current GitHub behaviour when the time comes.)

Options, best first:
1. ~~Buy the domain before sharing the site widely.~~ Not taken (see decisions log).
2. Host the new domain somewhere else (Cloudflare Pages / Netlify, both free) and keep the
   github.io build alive for a few months as a "we moved" page that reads old progress and
   forwards to `https://new-domain/#import=<compressed progress>`.
3. Rely on users exporting and importing (worst UX).

## 10. Phase 2: optional sign-in and sync (planned, not built)

Sign-in doesn't technically need the custom domain, but it's planned to land with it.

- **Proposed**: **Supabase** (free tier: Auth with GitHub / Google / email magic link, plus
  Postgres with Row Level Security). One table:
  `progress(user_id uuid, slug text, status, first_solved_at, last_attempt_at, runs, submits,
  draft, updated_at, primary key (user_id, slug))` with an RLS policy `user_id = auth.uid()`.
  The anon key is public by design; RLS is what protects the data.
- **Alternative**: Firebase Auth + Firestore (equally free; NoSQL). Pick in the Phase 2 chunk.
- **Local-first sync**: `SyncedProgressStore` wraps `LocalProgressStore`: writes go local
  first and queue for upload; on sign-in, pull, merge (§7 rule), push; on later visits, pull
  changes newer than the last sync. Signing out keeps local progress.
- Free-tier caveat to check then: Supabase pauses inactive free projects after a period of no
  traffic; a scheduled ping or a paid plan may be needed once people depend on it.
- Privacy page needed once accounts exist (what's stored, how to delete your account).

## 11. Testing and verification

- **Vitest** (`npm test`): grader (`src/lib/grader/compare.test.ts`), engine session rules
  (`src/lib/engine/session.test.ts`), the build on the pilots and on `tools/fixtures/broken/`
  (`tools/build-problems.test.ts`); later: merge rules, store migrations, filter logic.
- **Build gates**: `tools/build-problems.ts` runs on every CI build (see `CONTENT.md` §4).
- **Playwright** (`npm run test:e2e`, specs in `e2e/`; built in chunk 4): runs against the
  production build served at `/sql-atlas/`, in the installed Google Chrome (`channel: 'chrome'`,
  no browser download; GitHub's runners have Chrome too). CI runs it before deploying. Covers:
  list filtering, solve a problem end to end (type, run, submit, accepted,
  status shows on list after reload), wrong answer shows the diff, timeout recovery, the
  narrow-window notice, light/dark screenshots; run in Chromium, Firefox and WebKit.
- Lighthouse budget checked in chunk 11: list page LCP < 2 s; engine loads after first paint.
