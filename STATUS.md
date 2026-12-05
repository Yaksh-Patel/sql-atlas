# Status

**Current chunk:** 8, Local progress store. Read `docs/PLAN.md` → Chunk 8 and ARCHITECTURE §7
(progress storage).

**Where things stand (2026-12-05):** chunks 0–7 done. **Live at
https://yaksh-patel.github.io/sql-atlas/**; every push to `main` redeploys. PGlite is the engine
(spike: `docs/spikes/engine.md`). The site shell exists: theme tokens (contrast-tested), self-hosted
fonts, no-flash theme with toggle, header, footer, home placeholder, About, 404, a "coming soon"
stub for Progress, the **problem list with filters** (chunk 4) and the **workspace layout** (chunk 5: problem bar,
resizable panes, Description and Tables tabs, desktop notice) and the **editor + Run** (chunk 6:
CodeMirror, the PGlite worker, Run on the sample with "matches the example") and **Submit**
(chunk 7: all tests, first failure, verdict panel with the side-by-side diff). Runs and submits
already call `progress.recordRun` / `recordSubmit`, but the store is still the in-memory stub,
so nothing survives a reload until chunk 8. `npm run build` = problems + site; CI builds,
tests and deploys on `main`. `npm test` = 202 tests green; `npm run check` clean;
`npm run test:e2e` = 39 Playwright tests green (system Chrome; CI runs them too). Spike code in
`spikes/engine/` stays for the chunk 11 memory checks (its `node_modules` has `playwright-core`).

**Decided 2026-12-05 (Yaksh): Opus 5.5 for every chunk**; ignore the model tags in PLAN.

**Decided 2026-12-05 (Yaksh): desktop only for now** (window ≥ 1024 px; phones get a notice).

**Risks carried forward:** engine memory ~400 MB per tab (desktop Safari/Firefox check, chunk 11);
engine download ≈ 5.3 MB gzipped from Pages on a first visit (now loaded on page open with a
progress chip; the data dir is cached, the engine files rely on the HTTP cache, `max-age=600`).

**Decided 2026-12-05 (Yaksh):**
- Name **SQL Atlas**, repo `sql-atlas`, storage prefix `sql-atlas:v1:`.
- Licence MIT for code (`LICENSE`), CC BY 4.0 for `problems/` (`LICENSE-CONTENT`).
- PostgreSQL only for v1.
- No domain for now; launch on github.io and migrate progress later (chunk 13).
- Engine files served from GitHub Pages, not jsDelivr (Pages gzips them; ARCHITECTURE §8).

**Waiting on Yaksh:** nothing until chunk 10a (content review).

**Machine move:** Yaksh is leaving the current Mac in a few weeks. Everything needed to continue
is in this repo; see README → *Continue on a new machine*. Nothing lives outside the repo yet
(no keys, no local data).

---

## Log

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
