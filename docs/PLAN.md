# Plan

> **Read only the current chunk** (STATUS.md names it), not the whole file.

Asked for on 2026-12-05 (Yaksh): a public SQL practice site like LeetCode / DataLemur, with
categories, multi-select filters for difficulty and category, a question-beside-editor layout,
varied and strict test cases with Run and Submit, progress saved in the browser without sign-in,
optional sign-in later (with a custom domain), hosted on GitHub Pages for now, themed like the
personal site / ML Atlas. Everything in the repo so work can continue on another machine.

## Working mode

- One chunk per session by default, then `/clear`. When Yaksh says "do as many chunks as you
  can", run consecutive chunks, commit each separately, verify each before starting the next,
  and stop at anything that needs his eyes (content review, deploy settings, decisions).
- **Model**: **Opus 5.5 for every chunk** (Yaksh, 2026-12-05). The `sonnet`/`opus`/`haiku` tags
  on the chunks below are historical; ignore them and don't suggest switching models.
- Every chunk ends with: tests green, STATUS.md updated, a commit by explicit paths.
- Order is **risk-first**: the engine spike and grader come before any UI, because if
  in-browser Postgres can't isolate tests or kill runaway queries, the architecture changes.

## v1 at a glance

| # | Chunk | Model | Needs Yaksh |
|---|---|---|---|
| 0 | Decisions + GitHub repo ✅ | sonnet | ✅ name, repo |
| 1 | Engine spike (PGlite in a worker) ✅ | opus | |
| 2 | Problem format, build pipeline, grader, 3 pilot problems ✅ | sonnet + opus review | |
| 3 | App skeleton, theme, deploy to Pages ✅ | sonnet | ✅ enable Pages |
| 4 | Problem list + filters ✅ | sonnet | |
| 5 | Workspace layout + left pane ✅ | sonnet | |
| 6 | Editor + Run ✅ | sonnet | |
| 7 | Submit, verdicts, diff view ✅ | sonnet (opus for diff UX) | |
| 8 | Local progress store, export/import ✅ | sonnet | |
| 9 | Hints, solution, submissions, home, progress page ✅ | sonnet | |
| 9b | Editor upgrades (find/replace, multi-cursor, format, run selection, …) ✅ | | |
| 10a–c | Content: ~40 problems in three batches | sonnet write, opus review | ✅ review each batch |
| 11 | Polish: browsers, a11y, performance, SEO, motion | sonnet + opus design pass | ✅ final look |
| 12 | Launch v1 | haiku/sonnet | ✅ go-live |

Roughly 16 sessions for v1. Phase 2 (domain, sign-in) follows; see the end.

---

### Chunk 0: Decisions + GitHub repo · `sonnet` · ✅ DONE 2026-12-05
- ✅ Name: **SQL Atlas** (2026-12-05). Rename the folder, update CLAUDE.md, README,
  and the storage prefix (`sql-atlas:v1:`). ✅ done 2026-12-05.
- Create a **public** repo under the personal GitHub account (web UI or personal `gh`), add the
  remote over SSH, push `main`.
- ✅ PostgreSQL only for v1. Licence ✅ MIT + CC BY 4.0, files added 2026-12-05.
- Record answers in `docs/brainstorming/decisions.md`.
- **Done when:** repo on GitHub, decisions logged, STATUS points at chunk 1.

### Chunk 1: Engine spike · `opus` · ✅ DONE 2026-12-05 (GO: PGlite; see `docs/spikes/engine.md`)
- Throwaway Vite page in `spikes/engine/` (deleted or kept small at the end) that loads PGlite in
  a Web Worker and answers the eight questions in ARCHITECTURE §3 with numbers.
- Try the three isolation strategies; time an 8-test submit on 3 tables × 50 rows, plus one
  5,000-row test.
- Runaway query test: `SELECT count(*) FROM generate_series(1,1e9)` and a Cartesian join.
  Try `statement_timeout`; then worker terminate + re-init; record the recovery time.
- Write-protection test: user SQL `DROP TABLE orders;`, `UPDATE …`, `COMMIT; DELETE …`,
  multiple statements. None may affect the next test.
- Same query in Node PGlite vs browser PGlite: identical normalised results for numeric, date,
  timestamp, interval, boolean, NULL, text.
- **Done when:** `docs/spikes/engine.md` has the numbers and a go / no-go, ARCHITECTURE §3 is
  updated from Proposed to Decided (or switched to DuckDB-WASM with reasons).
- **Risks:** WASM size on slow connections; worker + bundler config (Vite `?worker`,
  `optimizeDeps.exclude`); single-user Postgres ignoring timeouts.

### Chunk 2: Problem format, build pipeline, grader · `sonnet`, grader rules reviewed on `opus` · ✅ DONE 2026-12-05
- Scaffold the real project now if not already (SvelteKit + TS + Vitest; see chunk 3 for UI).
- `problems/_taxonomy.yaml`, `problems/_domains/*.md` (2 domains to start).
- `tools/build-problems.ts`: parse front matter (zod schema), load each test into PGlite (Node)
  **with exactly the browser's engine settings** (ARCHITECTURE §3: start params, UTC, text
  parsers, schema per test, read-only cursor), so expected outputs match byte for byte;
  run reference, `alt/`, `traps/`, compute expected, run all quality gates in CONTENT §4,
  write `index.json` + one JSON per problem. Clear error messages naming the file and test.
- `src/lib/grader/compare.ts` + exhaustive unit tests (ARCHITECTURE §5).
- **3 pilot problems** (one per difficulty) written to the full CONTENT standard; they double
  as the format's test fixtures.
- A deliberately broken fixture (trap that passes; ambiguous ORDER) to prove the gates fire.
- **Done when:** `npm run build:problems` passes on the pilots and fails on the broken fixtures
  with readable messages; grader tests green.

### Chunk 3: App skeleton, theme, deploy · `sonnet` · Needs Yaksh (Pages setting) · ✅ DONE 2026-12-05 (live; Pages gzips the engine files)
- Already scaffolded in chunk 2 (`sv create` minimal + Vitest; Kit 3 keeps its config in
  `vite.config.ts`; `adapter-static` installed; `+layout.ts` sets `prerender = true`).
- SvelteKit `adapter-static`, base path from env, prerender all, `trailingSlash` set for Pages.
- `npm run build` must run `npm run build:problems` first (the site reads `static/data/`).
- Theme tokens from DESIGN.md as CSS custom properties, fonts, no-flash theme script, header
  (logo placeholder, nav, theme toggle), footer, 404, About stub.
- Difficulty / verdict / diff colours chosen and contrast-checked in both themes.
- GitHub Actions: build problems → unit tests → build → deploy to Pages. Yaksh sets
  *Settings → Pages → Source: GitHub Actions*.
- After the first deploy, check that Pages serves `pglite.wasm` / `pglite.data` gzipped
  (ARCHITECTURE §8). If not, switch the engine files to jsDelivr.
- **Done when:** the live URL shows the themed shell in light and dark; a push to `main`
  redeploys.

### Chunk 4: Problem list + filters · `sonnet` · ✅ DONE 2026-12-05
- `/problems` from `index.json`: table, status column (reads the
  store; empty until chunk 8, wire the interface now with an in-memory stub).
- Filters per PRODUCT.md: difficulty chips, category and domain multi-selects with search and
  live counts, Match any/all, status, search, sort, Random. State in the URL; Clear all;
  empty state. Pure filter logic in `src/lib/filters.ts` with unit tests.
- Motion: stagger in, `flip` on filter change.
- **Done when:** unit tests for filter combinations; Playwright: pick Medium + Hard + Joins,
  reload, same view.

### Chunk 5: Workspace layout + left pane · `sonnet` · ✅ DONE 2026-12-05
- `/problems/[slug]` prerendered for every problem. Header with back, number, title,
  difficulty, prev/next.
- Splitters (horizontal and vertical), keyboard-accessible, sizes remembered; focus mode.
- Desktop only: below 1024 px wide show the "built for desktop" notice (PRODUCT.md →
  Supported devices). No mobile layout.
- Description tab: statement markdown, tables-used schema, sample input tables, sample expected
  output; Tables tab. Result-table component (sticky header, NULL chip, numbers right-aligned,
  edge fades) built here and reused for outputs.
- **Done when:** every pilot renders correctly at 1920, 1440 and 1024 px wide, both themes; at
  800 px the notice shows.

### Chunk 6: Editor + Run · `sonnet` · ✅ DONE 2026-12-05
- CodeMirror 6, Postgres dialect, per-problem schema autocomplete, theme from tokens, font-size
  setting, `⌘/Ctrl+Enter`.
- Engine as specified in ARCHITECTURE §3 (copy the working pieces from `spikes/engine/worker.js`
  and `main.js`): module worker, start params, text values, dumped data dir for restarts, schema
  per test, read-only cursor, first-keyword check, error-position shift. Main-thread service:
  starts loading on page open, status chip with download progress, queue, 3 s deadline →
  terminate → restart from the data dir.
- Engine files: serve from Pages (decided 2026-12-05; ARCHITECTURE §8), not jsDelivr. Remove the temporary `engine-check/` step from `.github/workflows/deploy.yml`.
- Run: sample test only; output table, row count, time, "matches sample ✓/✗", errors with
  the Postgres message and line.
- **Done when:** Playwright types a correct and a wrong query on a pilot and sees the right
  outputs; a runaway query times out and the next run works.

### Chunk 7: Submit, verdicts, diff · `sonnet`, `opus` for the diff UX · ✅ DONE 2026-12-05
- Submit across all tests, stop at first failure, tick-in progress per test.
- Verdict panel: Accepted (celebration, `k/N`, runtime, Next problem); Wrong answer (test name,
  what it checks, input tables, your vs expected side by side with highlighted rows, plain
  reason); Error; Timeout with a hint.
- **Done when:** every pilot trap shows a sensible failure screen; reference shows Accepted.

### Chunk 8: Local progress store · `sonnet`
- `LocalProgressStore` implementing ARCHITECTURE §7: namespaced keys, versioned schema with
  `migrate()`, debounced drafts, last 20 submissions, cross-tab `storage` sync,
  `navigator.storage.persist()` after first solve.
- Wire into the list (status column, Status filter, progress bar) and the workspace (draft
  restore, attempted/solved).
- Export (JSON file), Import (merge with report), transfer link (compressed into URL hash).
- **Done when:** unit tests for merge rules and migration; Playwright: solve → reload → still
  solved; export → clear storage → import → restored.

### Chunk 9: Hints, solution, submissions, home, progress page · `sonnet` · ✅ DONE 2026-12-05
- Hints revealed one by one; Solution tab gated by confirm until solved; Submissions tab
  (load old code); Reset to starter.
- Home page: hero, progress summary, continue-where-you-left-off, category grid, featured.
- `/progress`: rings per difficulty, solved per category, export/import/transfer, reset, the
  plain-words storage note.
- **Done when:** all v1 pages exist and are reachable from the nav; Playwright smoke test of each.

### Chunk 9b: Editor upgrades · added 2026-12-05 (Yaksh asked for VS Code-like editing) · ✅ DONE 2026-12-05
*Done: tiers 1 and 2 in full, plus the word-wrap toggle from tier 3. Vim, coloured brackets,
indentation guides and the live syntax check went to the backlog. Box selection is
Shift+Alt+drag (VS Code), not Alt+drag, so Alt+click can add cursors. As built: PRODUCT →
Editor as built.*
Already working (checked 2026-12-05 in Chrome, keep them working): auto-close `( [ { ' "`,
wrap a selection in brackets/quotes, type over a closing bracket, Backspace deletes an empty
pair, bracket match highlight, `⌘/` comment, Alt+↑/↓ move line, Shift+Alt+↑/↓ copy line,
⌘⇧K delete line, ⌘[ / ⌘] and Tab / Shift+Tab indent, undo/redo, auto-indent on Enter,
table/column/keyword completion, error-line marker, A−/A+ font size.

**Tier 1: standard CodeMirror pieces, little code, do all of them**
- **Find and replace** in the editor (`⌘F`, `⌘⌥F`; Enter / Shift+Enter next/previous, regex and
  case toggles, go to line), themed with the tokens. Today `⌘F` opens the browser's find, which
  misses lines CodeMirror hasn't drawn. (`@codemirror/search`)
- **`⌘D` adds the next occurrence** of the selection; **`⌘⇧L` selects all occurrences**
  (VS Code bindings). Today `⌘D` does nothing useful.
- **Highlight other occurrences** of the selected word (`highlightSelectionMatches`).
- **Multiple cursors**: Alt+click adds a cursor, `⌘⌥↑/↓` adds one above/below, Escape back to
  one (`allowMultipleSelections`). Today the second cursor is refused.
- **Column (box) selection** with Alt+drag (`rectangularSelection` + `crosshairCursor`).
- **Drag-and-drop text** inside the editor with a drop cursor (`dropCursor`).

**Tier 2: SQL-specific, more work**
- **Format SQL**: a toolbar button and Shift+Alt+F (PostgreSQL dialect, e.g. `sql-formatter`),
  keywords upper-case, one undo step. Moved here from the backlog.
- **Run selection**: with text selected, Run executes only the selection, as DataGrip and pgAdmin
  do; the output says "Ran the selection". Submit always grades the whole editor.
- **Hover info**: a table or column name shows its type and table; a built-in function shows
  its signature and a one-line description.
- **Function completions** with the signature in the detail (`DATE_TRUNC(field, source)`,
  `COALESCE`, window functions) and argument placeholders to Tab through.
- **Keyboard shortcuts sheet**: a `?` button in the editor toolbar listing Run, Submit and the
  editing keys (⌘ or Ctrl shown per platform).
- **Click to insert**: clicking a table or column name in the Tables tab or a schema card
  inserts it at the cursor.

**Tier 3: preferences (only if cheap after tiers 1–2, else backlog)**
- Vim key bindings toggle (LeetCode offers one; `@replit/codemirror-vim`), saved in prefs.
- Word-wrap toggle (Alt+Z), saved in prefs.
- Coloured nested brackets (helps with nested subqueries); indentation guides.
- Live syntax check as you type (underline before Run). Investigate first: it needs a
  parse-only path in the worker that never blocks Run and costs nothing when the engine is busy.

- **Fixed already (2026-12-05):** after Select All, typing `(` replaced the whole query instead of
  wrapping it, and typing a letter left a stray empty line (Chrome and Edge). Keep the e2e test
  "brackets and quotes … Select All included" green; recheck in Safari and Firefox in chunk 11.
- **Done when:** Playwright covers find/replace, `⌘D`, multi-cursor, format (one undo step), run
  selection vs Submit, and the shortcuts sheet; the existing editor tests stay green.

### Chunks 10a / 10b / 10c: Content · `sonnet` to write, `opus` to review · Needs Yaksh
- 10a: 14 Easy. 10b: 16 Medium. 10c: 10 Hard (see CONTENT §5 for coverage targets).
- Each batch: write → build gates green → an Opus review pass (ambiguity, originality, trap
  realism, explanation quality) → Yaksh reviews in the live preview → fix → ship.
- Keep a coverage table in STATUS (categories × difficulty) so gaps are visible.
- **Done when:** batch merged to `main` and live; coverage table updated.

### Chunk 11: Polish · `sonnet`, one `opus` design pass · Needs Yaksh (final look)
- **Desktop browsers**: run the end-to-end suite and the engine (Run, Submit, timeout + restart,
  memory) in desktop Safari and Firefox as well as Chrome/Edge (~400 MB per tab measured on
  Chrome only). Phones are out of scope (desktop only for now).
- Keyboard-only pass; screen-reader labels on filters, splitters,
  verdicts; focus outlines.
- Performance: engine loads after first paint; list page LCP < 2 s on throttled 4G; JSON per
  problem lazy-loaded; fonts subset/preloaded.
- SEO: titles, descriptions, Open Graph image per problem (generated at build), sitemap,
  `robots.txt`.
- Motion review against DESIGN.md; reduced-motion check.
- **Done when:** Lighthouse ≥ 90 on list and workspace (performance, a11y, best practices, SEO).

### Chunk 12: Launch v1 · `haiku`/`sonnet` · Needs Yaksh
- README (what, how grading works, how to contribute a problem), About page final, GitHub issue
  templates ("report a problem with a question", "suggest a problem"), licence files (already added in chunk 0; check the README links).
- Optional privacy-friendly page-view counter (e.g. GoatCounter); decide with Yaksh.
- **Personal site entry** (asked by Yaksh, 2026-12-05): the SQL Atlas band in the home page's
  "Open resources" section (`Yaksh-Patel.github.io/index.md`) still says "Free · In development",
  "the problems are coming soon" and has an outlined "Preview the site" button. Once problems are
  playable, change it to say it's open (eyebrow, last sentence, button text, solid primary button
  like ML Atlas's), with the real problem count. Also check `about/index.md` there.
  **Also add** `Sitemap: https://yaksh-patel.github.io/sql-atlas/sitemap.xml` to the personal
  site's root `robots.txt` (crawlers only read robots.txt at the host root, so SQL Atlas's own
  `static/robots.txt` does nothing under `/sql-atlas/`; chunk 11).
- **Done when:** Yaksh announces it.

---

## Phase 2 (after v1; detail these chunks when v1 is live)

### Chunk 13: Custom domain · `sonnet` · Needs Yaksh (buy domain, DNS)
- Launch was on github.io (decided 2026-12-05), so users will have progress there. Follow
  ARCHITECTURE §9 **option 2**: serve the new domain from Cloudflare Pages / Netlify, keep the
  github.io build as a "we moved" page that forwards progress via `#import=…`, and only then
  announce the new address. Don't set a custom domain on the GitHub Pages repo itself (that
  redirects server-side and strands the data).

### Chunk 14: Sign-in + sync design · `opus` · Needs Yaksh (accounts)
- Choose Supabase vs Firebase, write the schema and RLS policy, sync protocol and conflict rules
  (ARCHITECTURE §10), privacy page draft. Keys outside the repo (`~/.sql-atlas/`) and in CI secrets.

### Chunk 15: Sign-in + sync build · `sonnet`
- `SyncedProgressStore`, sign-in UI (header avatar menu, "sync your progress" prompt after a few
  solves), first-sign-in merge, sign-out, delete account.

### Backlog (unordered)
**TOP PRIORITY: your own test cases** (Yaksh, 2026-12-06, "similar to LeetCode"). A "Custom
test" beside the example: the solver edits the input rows of the problem's tables (a small
grid per table, or INSERT text prefilled from the example), Run then runs their query and the
reference solution on that data and shows both outputs side by side (`SideBySide.svelte`).
Builds on "Run on this test" (chunk 12 follow-up: Run can already target any loaded test via
`engine.run(sql, test)`). Needs: a worker message to load one extra schema from user SQL
(sandboxed like any query: statement limits, the 3 s deadline, only INSERTs into the problem's
tables), a reference run on it, saving custom tests per problem in the progress store (drafts
already work this way), and a note that a custom test checks nothing hidden. Plan it as its own
chunk before 10d. ·
**Content review of the launch set** (Yaksh, 2026-12-06: "keep in backlog, will check later in
detail"). He has looked over the live site; the detailed pass over the 40 problems is still to
do. The judgment calls to check are listed in STATUS under *Batch 10a*, *10b* and *10c* (the main
one: 0013 counts each record with no email as its own patient). Do it before 10d, so its lessons
shape the next batch. ·
**Page-view counter** (chunk 12, deferred): GoatCounter or similar needs an account in Yaksh's
name, and the site says nothing leaves the browser; decide with him if he wants numbers. ·
**ML Atlas sitemap**: `ml-guide` has no `sitemap.xml`; if it gets one, add its line to the
personal site's root `robots.txt` next to SQL Atlas's. ·
**Many more problems, planned as proper chunks** (Yaksh, 2026-12-06). After his review of the
40-problem launch set, plan content chunks (10d, 10e, …) of ~10 problems each, every one with a
coverage goal, written by parallel agents and reviewed like 10a–c. Start with **10d** from these
non-overlapping ideas, aimed at the thin spots (strings, set-ops, having, cohorts, funnels: one
problem each; marketing 3, gaming and social 2):
customers who bought from every category (relational division; having) · reconcile two stock
snapshots: added, removed, changed (set-ops, data-cleaning) · campaign tags out of landing-page
URLs with `split_part`/regex (strings) · messy phone numbers with `regexp_replace` (strings) ·
working days between dates excluding weekends and holidays (dates) · spend quartiles with
`NTILE` and who moved between them (window-functions) · monthly revenue-retention matrix, months
0–3 as columns (cohorts, pivoting; hard) · median time between funnel steps, in order, within 7
days (funnels, percentiles; hard) · lapsed and returning players after 14+ days away (lag-lead;
gaming) · reshare chain depth (recursive-ctes; social) · bundle price from nested sub-bundles
(recursive bill of materials). Open question for Yaksh: add a `json` (jsonb) category to the
taxonomy? ·
**Mobile and tablet support** (layouts, touch editor, and a real-phone check of engine memory:
see `docs/spikes/engine.md` → Memory) ·
Study plans / curated lists · bookmarks and notes · playground per domain · DML problems
graded on table state · "explain this error" helper · streak calendar ·
GitHub Discussions link per problem · **MySQL** (no in-browser engine: needs a hosted database,
which could cost money; or start with per-problem "In MySQL" notes; see
`docs/brainstorming/decisions.md`) · second dialect (DuckDB or SQLite) toggle · problem
contribution guide and PR template ·
**Editor extras from chunk 9b tier 3**: Vim key bindings toggle (`@replit/codemirror-vim`,
saved in prefs), coloured nested brackets, indentation guides, live syntax check as you type
(needs a parse-only path in the worker that never blocks Run and costs nothing while the engine
is busy; investigate first). ·
**Longer time limit for slow but correct answers** (Yaksh, 2026-12-06): the browser stops a
query at 3 s (`DEADLINE_MS`), so a correct but quadratic approach can time out. Seen in 0040,
whose `NOT EXISTS` alt took 15 s on the generated test and was removed (build gate 10 now keeps
every reference and alt under 1 s). Check whether to raise the limit, scale it per problem or
per test size, or say "correct but too slow" instead of a plain timeout.
