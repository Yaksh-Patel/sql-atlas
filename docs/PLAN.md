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
- **Model**: **Opus 5.5 by default** (Yaksh, 2026-12-05). **Fable 5.2 only where a v1.1 chunk
  names it** (Yaksh, 2026-12-11: chunks 18, 19 and 21). The `sonnet`/`opus`/`haiku` tags on the
  older chunks are historical; ignore them and don't suggest other switches.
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
| 10a–c | Content: ~40 problems in three batches ✅ | sonnet write, opus review | ✅ review each batch |
| 11 | Polish: browsers, a11y, performance, SEO, motion ✅ | sonnet + opus design pass | ✅ final look |
| 12 | Launch v1 ✅ | haiku/sonnet | ✅ go-live |

Roughly 16 sessions for v1. **v1 is live (2026-12-06).** The ordered **Post-launch** chunks
are all built (12b ✅ → 10d ✅ → 12d ✅ → 10e ✅ → 12e ✅ → 12f ✅ → 10f ✅ → 12g ✅ → 12h ✅ →
12i ✅ → 12j ✅ → 10g ✅ → 10h ✅). **Content is paused at 107 problems** (Yaksh, 2026-12-10).
**Next: the v1.1 quality pass** (chunks 16–21, near the end of this file). Phase 2 (domain,
sign-in) is parked and lives in `docs/PLAN-2.md`.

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

### Chunk 8: Local progress store · `sonnet` · ✅ DONE 2026-12-05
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

### Chunks 10a / 10b / 10c: Content · `sonnet` to write, `opus` to review · Needs Yaksh · ✅ DONE 2026-12-06 (40 live; Yaksh's detailed review is chunk 12c)
- 10a: 14 Easy. 10b: 16 Medium. 10c: 10 Hard (see CONTENT §6 for coverage targets).
- Each batch: write → build gates green → an Opus review pass (ambiguity, originality, trap
  realism, explanation quality) → Yaksh reviews in the live preview → fix → ship.
- Keep a coverage table in STATUS (categories × difficulty) so gaps are visible.
- **Done when:** batch merged to `main` and live; coverage table updated.

### Chunk 11: Polish · `sonnet`, one `opus` design pass · Needs Yaksh (final look) · ✅ DONE 2026-12-06 (Yaksh: "looks good")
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

### Chunk 12: Launch v1 · `haiku`/`sonnet` · Needs Yaksh · ✅ DONE 2026-12-06 (announcement dropped by Yaksh, 2026-12-10)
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
- **Outcome (2026-12-06):** README, issue forms, About, CONTENT fix done (`d1e0524`). Page-view
  counter deferred (Backlog). Personal site: the band says it's open, About mentions SQL Atlas,
  root `robots.txt` lists the sitemap (`65eb99e`); then, at Yaksh's ask, the two open-resource
  bands moved off the home page to a new **Resources** tab/page (`/resources/`, `a534ac2`):
  future open resources go there. Also shipped after launch prep, from Yaksh's use of the site:
  clearly visible one-line selections (`28d2137`), framed "Your output"/"Expected" sides and
  **Run on this test** (`b594f01`). The announcement was dropped (Yaksh, 2026-12-10).

---

## Post-launch (v1.x), in this order

Decided 2026-12-06 (Yaksh asked for everything said so far to be planned before clearing the
chat). One chunk per session, as before.

### Chunk 12b: Your own test cases · Needs Yaksh (look at the UX) · **Built 2026-12-06**
*As built:* INSERT text (not a grid), a third results tab "Custom test", one test per problem
(the store keeps a list). Details in PRODUCT (workspace) and ARCHITECTURE §3, §7. Open: Yaksh's
look at the UX.
Yaksh, 2026-12-06: "self adding a test … similar to LeetCode, where I can check whatever test
case I want to introduce." Builds on **Run on this test** (shipped `b594f01`): the page has a
`runOn` state, Run calls `engine.run(sql, test)` and compares with that test's expected output,
and `SideBySide.svelte` shows both outputs with differences marked.
- **UX:** a "Custom test" choice next to "the example" for Run (e.g. a small selector above the
  output, or a "+ Custom test" action). It opens an editor for the input: one block per problem
  table, prefilled from the example's rows (`p.sampleTables`), editable either as a small grid or
  as `INSERT` text (decide in the chunk; INSERT text is simpler and handles NULLs and types).
  Run on it shows your output beside the **reference solution's** output on that data, with a
  note that a custom test checks nothing hidden and never affects Submit or the solved status.
- **Engine:** a worker message that creates one more schema from the problem's `schema.sql`
  plus the user's rows, then runs both queries there. Treat the user's input like any query:
  only `INSERT … VALUES` into the problem's own tables (reject anything else before running),
  the same 3 s deadline and worker restart, and reload the custom schema after a restart.
  Postgres types do the validation (a bad date is a normal error shown to the user).
- **Reference output:** the reference solution is already in the page data (Solution tab), so
  run it on the custom schema in the same worker. The custom input can make the reference
  error; show that plainly ("the reference solution doesn't handle this input").
- **Storage:** keep custom tests per problem in the progress store (like drafts: namespaced
  key, through the `ProgressStore` interface, included in export/import). Several named custom
  tests per problem would be nice; one is enough for v1 of the feature.
- **Tests:** unit tests for the INSERT-only check and the store; e2e: add a custom test, Run,
  see both outputs, edit, survive a reload, a restart after a runaway query, and Submit unaffected.
- **Done when:** a solver can add, edit, run and delete their own test on any problem, and the
  full e2e suite is green.

### Chunk 12c: Content review of the launch set · Needs Yaksh (he reviews) · **Deferred**
Yaksh, 2026-12-06: "nothing to review for now", so 10d goes first; 12c runs whenever he brings a
list (it can share a session with any later chunk).
Yaksh, 2026-12-06: "keep in backlog, will check later in detail." He looked over the live site;
the detailed pass over the launch problems is still to do (10d went first, on his say-so). The judgment calls to check are listed in `docs/archive/STATUS-v1.md` under *Batch 10a*, *10b*, *10c*
(the main one: 0013 counts each record with no email as its own patient). Session shape: he
goes through problems (live site or the files), lists changes; apply them, rebuild, keep every
gate and the e2e matrix green.
- **Done when:** his list is applied and live.

### Chunk 10d: Content batch (~10 problems) · Needs Yaksh (review) · **Built 2026-12-06**
Built: 13 problems, 0041–0053 (2 JSON); every thin spot now has 2+. Awaiting his review on the
live site; judgment calls in `docs/archive/STATUS-v1.md` under *Batch 10d*.

Yaksh, 2026-12-06: "add many more problems … plan it in proper chunks." Batches of ~10, each
with a coverage goal, written by parallel agents (he asks for speed) and reviewed like 10a–c,
then he reviews on the live site. Same rules: CONTENT.md (original, no real companies, rule 8,
3–6 traps each caught by a hidden test, gate 10 speed).
10d aims at the thin spots (strings, set-ops, having, cohorts, funnels: one problem each;
marketing 3, gaming and social 2), from these non-overlapping ideas:
customers who bought from every category (relational division; having) · reconcile two stock
snapshots: added, removed, changed (set-ops, data-cleaning) · campaign tags out of landing-page
URLs with `split_part`/regex (strings) · messy phone numbers with `regexp_replace` (strings) ·
working days between dates excluding weekends and holidays (dates) · spend quartiles with
`NTILE` and who moved between them (window-functions) · monthly revenue-retention matrix, months
0–3 as columns (cohorts, pivoting; hard) · median time between funnel steps, in order, within 7
days (funnels, percentiles; hard) · lapsed and returning players after 14+ days away (lag-lead;
gaming) · reshare chain depth (recursive-ctes; social) · bundle price from nested sub-bundles
(recursive bill of materials).
- **JSON, decided 2026-12-06 (Yaksh): yes, small.** Steps: (1) `json` ("JSON") in
  `_taxonomy.yaml`; a CONTENT rule: answers return plain columns, never jsonb, and JSON in test
  data stays short enough to read; (2) editor catalogue (`src/lib/editor/functions.ts`): `->`,
  `->>`, `jsonb_array_elements`, `jsonb_typeof`, `jsonb_extract_path_text` for hover and
  completion; (3) check how jsonb values look in schema cards and sample tables (long values may
  need trimming); (4) custom tests: add `json`/`jsonb` to `TYPE_WORDS` in `custom-test.ts` so
  `jsonb '…'` is accepted (`'…'::jsonb` already is); (5) two problems: Easy, event-property
  fields + filter (product-analytics); Medium, unnest an order's items array and aggregate
  (e-commerce or marketing). The other ~9 come from the ideas above.
- **Then 10e, 10f, …:** plan each batch's coverage goal from the coverage table at the end of
  the previous one.
- **Done when:** the batch is live and Yaksh has reviewed it.

### Chunk 12d: Slow but correct answers · **Done 2026-12-09**
Built: option 3, Yaksh's pick 2026-12-09 ("go ahead with your recommendation"). Submit runs a test
past 3 s once more with 20 s; right output then is "Correct, but too slow" (not solved), with a
Stop button during the second run. ARCHITECTURE §5 item 6.

Yaksh, 2026-12-06: "for the alternative but correct solution keep in backlog to check for
extending time limit." The browser stops a query at 3 s (`DEADLINE_MS`), so a correct but
quadratic approach can time out. Seen in 0040, whose `NOT EXISTS` alt took 15 s on the
generated test and was removed (build gate 10 keeps every reference and alt under 1 s).
Decide between: raising the limit, scaling it per problem or per test size, or reporting
"correct but too slow" (run the slow query once more with a longer limit and compare) instead
of a plain timeout. Small chunk; can share a session with another.

### Order from here (Yaksh, 2026-12-09)
**10e → 12e → 12f → 10f**, one per session. Problem reviews (12c, 10d, and each new batch) run
in the background as Yaksh solves problems at his own pace; apply his lists whenever he brings
them. Phase 2 stays parked.

### Chunk 10e: Content batch, thinnest spots (~12 problems) · Needs Yaksh (review, at his pace) · **Built 2026-12-10**
Built: 12 problems, 0054–0065 (list approved by Yaksh 2026-12-09). Judgment calls and the
coverage table for the next batch are in `docs/archive/STATUS-v1.md` under *Batch 10e*.
Same process as 10d: plan the list first and show it to Yaksh before writing (he asked to see
it), then parallel writers, review against CONTENT.md (original, rule 8, rule 9, 3–6 traps each
caught by a hidden test, gate 10), full matrix and e2e green, push, check CI and the live site.
Coverage goals (from the table under *Batch 10d* in `docs/archive/STATUS-v1.md`):
- **Easy** window functions, ranking and CTEs (none today; a beginner jumps straight to Medium).
- **Medium/Hard strings** (all three are Easy).
- **having** and **set-ops** at Medium and Hard (two each, none Hard).
- A **Hard json** problem (nested arrays, or key/value pairs reshaped into rows).
- A **Medium filtering** problem (all four are Easy).
- Keep domains balanced (gaming and social are lowest, 4 each).
- **Done when:** the batch is live; Yaksh's review joins the backlog.

### Chunk 12e: Study plans · Needs Yaksh (pick the plans' names and order) · **Built 2026-12-10**
Built as drafted (Yaksh approved the five plans as listed, 2026-12-10); PRODUCT → *Study plans*.
Curated paths through the problems, the way LeetCode's study plans work (the feature, not their
content). Sketch for the session to refine:
- A `/plans/` page and one page per plan: a short intro, then ordered steps (problem cards with
  status), progress `k/N`, "Continue" to the next unsolved one.
- Plans as data in the repo (`problems/_plans.yaml`: slug, title, blurb, ordered problem slugs,
  optional section headings), checked by the build (every slug exists, no duplicates).
- First plans, from the ~65 problems after 10e: *SQL basics* (filtering → aggregation → joins),
  *Window functions, start to finish*, *Dates and time*, *Interview warm-up* (~15 mixed), *Hard
  set*. Yaksh confirms names and order.
- Progress comes from the existing store (no new storage keys unless a plan needs "started").
  Home gets a small "Study plans" band; problem pages show "Step 4 of 12 in <plan>" with
  prev/next inside the plan when opened from one (`?plan=` in the URL).
- Prerendered like every route; e2e + axe for the new pages, both themes.
- **Done when:** the plans page and at least four plans are live.

### Chunk 12f: Editor extras (chunk 9b tier 3 leftovers) · **Built 2026-12-10**
All four built, behind a gear menu in the editor toolbar (PRODUCT → *Editor settings*). The live
check turned out cheap (PGlite's `describeQuery`: parse + analyse, never execute, ≈ 1–3 ms,
skipped while the engine is busy), so it was built rather than parked (ARCHITECTURE §3).
- **Vim key bindings** toggle (`@replit/codemirror-vim`), saved in prefs, in the editor's
  settings; Escape must still leave the editor for keyboard users (check the a11y focus rules).
- **Coloured nested brackets** (helps with nested subqueries) and **indentation guides**, both
  readable in both themes (contrast-tested like the other syntax colours).
- **Live syntax check as you type**: investigate first. It needs a parse-only path in the
  worker that never blocks Run and costs nothing while the engine is busy; if that isn't cheap,
  write down why and leave it in the backlog.
- **Done when:** the toggles are live, saved across reloads, with e2e + axe green.

### Chunk 10f: Interview-pattern batch (~12–15 problems) · Needs Yaksh (review, at his pace) · **Built 2026-12-10**
Built: 15 problems, 0066–0080 (list approved by Yaksh 2026-12-10). Judgment calls in `docs/archive/STATUS-v1.md`
under *Batch 10f*; the checklist is in `docs/brainstorming/interview-patterns.md`.
Yaksh, 2026-12-09: "scrape LeetCode problems and if similar ones are not added then add those
too, even where the topics are covered, for more practice." **Changed to fit the rules:** no
scraping, and nothing copied or paraphrased from LeetCode or any other site (CLAUDE.md
non-negotiable 2, CONTENT rule 1; scraping also breaks their terms of service, and the repo is
public). Instead:
1. Write a checklist of the SQL **techniques** that interview practice sets drill, from general
   knowledge (techniques aren't anyone's content), for example: Nth highest value with ties,
   consecutive runs (3+ in a row), top N per group, duplicate rows to delete or keep, pairs
   that appear in both directions, running balance with resets, first and last per group,
   rows with no match on either side, year-over-year change, median without PERCENTILE,
   exchange adjacent rows, hierarchy depth, pivot with dynamic-looking columns, date spine
   with gaps filled.
2. Mark each technique as covered (with the problem ids) or missing, and save the checklist in
   `docs/brainstorming/interview-patterns.md` so later batches can use it.
3. Write original problems for the missing ones, and a second, different-scenario problem for
   the most-practised patterns even where one exists (Yaksh wants more practice, not only new
   topics). Own scenarios, domains, data, wording and titles, as every batch.
- **Done when:** the checklist is in the repo and the batch is live.

### Chunk 12g: Home page and study-plan tiles, decluttered · Needs Yaksh (final look) · Built 2026-12-10
Yaksh, 2026-12-10: the study-plan tiles and the whole home page look cluttered; cut the write-ups
(the hero's "Write SQL. Find out if it's actually right." headline and its lede), replace the
home's plan band with one big Study plans tile, redesign the plan tiles as a small table with a
difficulty-coloured bar, and show the overall solved percentage. The home layout below is my
design (he asked for one that is more visual and less wordy); he gives it the final look.

**Plan tile** (`PlanCard.svelte`, one variant only; the `compact` variant goes):
```
┌──────────────────────────────┐
│ Window functions           → │   plan title, large; no blurb on the tile
│                              │
│ Easy                   3 / 4 │   one row per difficulty the plan has
│ Medium                5 / 14 │   (a level with 0 problems has no row, so
│ Hard                   1 / 4 │    SQL basics shows Easy + Total only)
│ ──────────────────────────── │
│ Total                 9 / 22 │   solved / total, numbers right-aligned
│ ▰▰▰▱▱▱▱▱▱▱▱▱▱▱▱▱▱▱▱▱▱▱▱▱▱▱▱▱ │   one bar, left to right, segments coloured
└──────────────────────────────┘     --easy / --medium / --hard
```
- The bar is the problems page's segmented bar (`.bar` / `.seg--easy|medium|hard` in
  `src/routes/problems/+page.svelte`): each segment's width is that difficulty's solved count
  over the plan's total, so the coloured part is the plan's progress and its colours say which
  levels it came from. Lift it into a shared component (`DifficultyBar.svelte`) and use it in
  both places, so the two never drift.
- Row labels in the difficulty text colours already used for the pills; numbers in tabular
  figures. The blurb moves to the plan's own page only (it stays there).

**`/plans/`**: kicker and lede removed; the `h1` and the grid of tiles (2 or 3 per row at
desktop widths). Plan pages (`/plans/<slug>/`) unchanged apart from using the shared bar.

**Home** (top to bottom; desktop ≥ 1024 px only, as everywhere):
1. **No hero copy.** The kicker, headline, lede and demo figure go. A one-line `h1`
   ("Practise PostgreSQL in your browser", small, left) with **Browse problems** on the right is
   all that stays on top; the page's meta description keeps the longer pitch for search. "How
   grading works" lives in About (already linked from the header/footer).
2. **One row of three equal tiles**, the page's centre of gravity:
   - **Continue / Start**: as today (number, title, difficulty pill, one button), with its
     helper line shortened ("No sign-up, progress stays in this browser" moves to About).
   - **Your progress**: the existing `Ring` with the **overall percentage** in its centre
     (whole percent, rounded down so 99.6 % doesn't read 100 % before the last problem), and
     `34 / 80 solved` beside it; the Easy / Medium / Hard bars stay as counts only (no
     per-level percentages). The tile still links to `/progress/`.
   - **Study plans**: one big tile linking to `/plans/`: the title, "5 plans", and a stack of
     five thin bars (one per plan, the same segmented colours) as a visual hint of progress
     [changed after build, Yaksh 2026-12-10: the bars didn't read; now each plan's name and
     solved/total, "Study plans" as the big title],
     no plan names or blurbs. Replaces the current band of compact plan cards and its "All
     study plans →" link.
3. **Practise by topic**: kept (it is the fastest way into the list), as compact chips: label,
   `n/total`, thin bar.
4. **Featured problems: removed.** Continue/Start already picks the next problem, and the list
   is one click away; the section repeated both.

Rules: no new storage keys; everything reads progress after mount, as now; no copy longer than
one line anywhere on home. Update the tests that pin the old layout: `pages.spec.ts` (*home:
start, continue, featured and topics*), `plans.spec.ts` (home band → home tile, card counts),
`a11y.spec.ts` (home scans, focus order), and `[data-home-solved]` / `[data-plan-solved]` hooks
(keep the hooks, move them). Screenshots of home, `/plans/` and a plan page in both themes,
checked by eye, empty and with progress.
- **Done when:** the new home and plan tiles are live, e2e + axe green in both themes, and Yaksh
  has had his look.

### Order from here (Yaksh, 2026-12-10)
**12h → 12i → 12j → 10g**, one per session (or several in one go if he asks). Problem reviews
still run in the background at his pace; Phase 2 stays parked. Not taken: DML problems graded on
table state (Yaksh said no on 2026-12-10; it stays in the Backlog).

### Chunk 12h: "Explain this error" helper · **Built 2026-12-10**
When a query fails, a plain-English line under Postgres's own message says what it means and
what to try. Everything stays in the browser (a static catalogue; no model, no server).
- **Catalogue** `src/lib/errors/explain.ts`: entries keyed on SQLSTATE (the engine already
  passes `err.code`; `session.ts` `QueryError`) plus a message pattern where one code covers
  several mistakes. Each entry: a one-line *meaning* and a one-line *try*, with the names from
  the message filled in (`column "amount"` → "add `amount` to GROUP BY, or wrap it in an
  aggregate such as SUM"). Start with the ~20 a learner hits most, e.g.:
  - 42803 column must appear in GROUP BY · aggregate in WHERE (→ HAVING)
  - 42703 unknown column, with a "did you mean `order_date`?" from the problem's schema (edit
    distance), and the alias-used-in-WHERE case (an alias from SELECT isn't visible in WHERE)
  - 42P01 unknown table (did you mean, from the schema) · 42702 ambiguous column (qualify it)
  - 42601 syntax error near …: trailing comma before FROM, missing comma, a reserved word used
    as a name (`order`, `user`: quote it or rename it), unclosed quote or bracket
  - 42883 no function/operator for these types (cast with `::date`, `::numeric`) · 42804
    type mismatch in CASE / UNION / COALESCE branches · 42P10 ORDER BY not in a SELECT
    DISTINCT list · 42P20 window function in WHERE (wrap it in a subquery or CTE)
  - 21000 subquery returned more than one row (use IN, or LIMIT 1 with ORDER BY) · 22012
    division by zero (NULLIF) · 22P02 invalid input for a type · 22008 date out of range ·
    2201B bad regex · each UNION query needs the same number of columns · recursive CTE
    without UNION / stack depth (no stopping condition)
  - No entry → nothing extra shows (Postgres's message stays as it is today).
- **Where it shows**: `RunOutput.svelte` under the error box for Run, a Submit that ends in an
  error, and custom tests; and as the check-as-you-type underline's hover text (12f) where the
  check has the same error. One line each for meaning and try; no wall of text. The SQL names
  in it in code style.
- **Tests**: every catalogue entry carries a sample query, and a unit test runs each sample in
  PGlite and asserts the entry matches the real error, so a PGlite upgrade that rewords a
  message fails the test instead of silently dropping the hint. e2e: GROUP BY and unknown
  column (with did-you-mean) on a real problem; axe in both themes.
- **For Yaksh**: the wording of the catalogue (a list in `docs/archive/STATUS-v1.md` to skim).
- **Done when:** live, unit + e2e + axe green.

### Chunk 12i: Bookmarks and notes · **Built 2026-12-10**
A star to save a problem for later, and a private note per problem, both in this browser.
- **Store** (through `ProgressStore` only, non-negotiable 5): `bookmarked(slug)`,
  `bookmarks()`, `setBookmark(slug, on)`, `note(slug)`, `saveNote(slug, text)`. Keys
  `sql-atlas:v1:bookmarks` (slug → savedAt) and `sql-atlas:v1:note:<slug>` (`{ text, savedAt }`,
  one key per note, as drafts are). Export file gains optional `bookmarks` and `notes` (no
  version bump, as `customTests`); merge: newest `savedAt` wins per problem, an un-bookmark
  keeps a dated tombstone so an import doesn't bring it back. Transfer links carry bookmarks,
  not notes (length). Reset clears both.
- **Workspace**: a star toggle beside the problem title (`aria-pressed`, keyboard shortcut in the
  shortcut sheet); a **Notes** tab in the left pane after Submissions: a plain textarea
  (monospace, not rendered as markdown), saved as you type (debounced, like drafts), a quiet
  "Saved" mark, 5,000-character cap with a counter near the cap.
- **Problem list**: a small star on bookmarked rows and a note mark on rows with a note;
  **Bookmarked** as a filter option (in the Status filter group, kept in the URL like the
  others). `/progress`: a "Bookmarked" count linking to that filter.
- **Tests**: store unit tests (save, toggle, merge with tombstones, export/import, reset); e2e
  star + filter + note survives reload; axe in both themes.
- **For Yaksh**: where the star sits, and whether notes belong in transfer links.
- **Done when:** live, unit + e2e + axe green.

### Chunk 12j: Activity calendar and streaks on /progress · **Built 2026-12-10**
A GitHub-style grid of the last 53 weeks on `/progress`, a cell per day shaded by activity, with
the current and longest streak beside it.
- **Data**: runs aren't timestamped today and submissions keep only the last 20 per problem, so
  the store gains a per-day log: `sql-atlas:v1:activity`, `{ "2026-12-10": { runs, submits,
  solved } }`, keyed on the browser's **local** date, written by `recordRun` / `recordSubmit`.
  Back-filled once from what exists (submission times, `firstSolvedAt`, `lastAttemptAt`), so
  past activity isn't blank on first view. Export/merge: per day, the larger of each count.
  Reset clears it. Store API: `activity()`.
- **Streaks**: an active day = at least one Submit (a Run alone doesn't count, so the streak
  means real attempts; Yaksh can flip that). Current streak still counts today until midnight
  if yesterday was active. Pure helpers in `src/lib/stats.ts` (unit-tested, incl. month and
  year edges and DST days).
- **UI**: the grid in the `/progress` page under the rings (month labels, weekday labels Mon /
  Wed / Fri, 4 shades of the accent + empty, `--bg-alt` for no activity); hover/focus shows
  "3 submissions, 1 solved · Thu 4 Dec"; the grid is one image to screen readers with a text
  summary ("Active on 23 days in the last year; current streak 3 days, longest 9"). Home gets
  nothing new unless Yaksh asks (12g just decluttered it).
- **Tests**: helpers unit-tested; e2e with a seeded log (grid cells, streak numbers, tooltip);
  axe; screenshots in both themes, empty and with a year of seeded activity.
- **For Yaksh**: what counts as an active day, and the shades.
- **Done when:** live, unit + e2e + axe green.

### Chunk 10g: Content batch (~12 problems) · Needs Yaksh (review at his pace) · **Built 2026-12-10**
Built: 13 problems, 0081–0093 (list approved by Yaksh 2026-12-10). Judgment calls in `docs/archive/STATUS-v1.md` under
*Batch 10g*.
Same method as 10e/10f: I propose a list first (title, difficulty, domain, category, the trap),
Yaksh approves, then parallel writers, one per domain pair, each in its own `_w10g-<name>/`
scratch folder, reviewed and merged here.
- **Year-over-year** (the only technique left uncovered in
  `docs/brainstorming/interview-patterns.md`): one Medium, one Hard (a year with no data, a
  partial current year).
- **Thinnest categories** (counts at 80 problems: cohorts & retention 2, funnels & conversion 2,
  anti-joins 3, pivoting 3, JSON 3, UNION/INTERSECT 4, recursive CTEs 4, medians &
  percentiles 4, subqueries 4): bring each of the first five to 4+, then the next ones.
- **A second scenario** for the most-practised interview patterns where only one problem has
  it (from the checklist).
- Keep the Easy/Medium/Hard mix near a third each; update the checklist and add the new
  problems to the study plans where they fit (blurb counts).
- **Done when:** the list is approved, the batch is live, CI green.


### Chunk 10h: Content batch (~14 problems) · Needs Yaksh (review at his pace) · ✅ DONE 2026-12-10 (live)
Built: 14 problems, 0094–0107 (list approved by Yaksh 2026-12-10). Judgment calls in `docs/archive/STATUS-v1.md` under
*Batch 10h*.
Same method as 10g. Every checklist row is covered, so the list adds new techniques (weighted
ratios, as-of joins, unpivot, overlapping pairs, bucketing, PERCENT_RANK / CUME_DIST, FIFO,
recursive calculation, connected components, linear attribution, MRR bridge), lifts the thinnest
categories and adds Hard problems. **Proposed 2026-12-10** in
`docs/brainstorming/interview-patterns.md` → *Batch 10h* (14 problems, 0094–0107).
- After approval: parallel writers, one per domain (pair), each in its own `_w10h-<name>/`;
  add the new techniques as checklist rows; place the problems in the study plans.
- **Done when:** the list is approved, the batch is built, CI green.


### Content paused at 107 problems (Yaksh, 2026-12-10)
"lets keep it till these many problems for now". No batch 10i is planned. If he restarts
content, use the 10g/10h method (propose a list in `docs/brainstorming/interview-patterns.md`,
he approves, parallel writers two problems each in `_w10i-<name>/`; seven Opus writers at once
hit the 5-hour spend limit in 10h). Candidates then: distinct users over a rolling 7 days, and
the thin spots in `docs/archive/STATUS-v1.md` → *Coverage after 10h*.

---

## v1.1: quality pass (planned 2026-12-11)

**Ran in parallel on 2026-12-11 (done): chunks 17, 20 and 21a.** They touched separate
files:
- **17** edits only `problems/*/problem.md` (statement body and hints). Writers run only
  `build:problems --check`, which writes nothing.
- **20** owns `.github/`, the Playwright and Vitest config, `e2e/` and the test files. It is the
  only agent that builds the site or runs Playwright (`build/` and port 4173 are shared).
- **21a** is read-only. It screenshots the live site and writes one critique file.

No test depends on statement wording (checked 2026-12-11). Held back: 18 (needs 17's text), 19
(after 18, which may add tests too) and 21b (needs Yaksh's picks, and it clashes with 20 over
`src/` and `e2e/`). About spend: 17's writers go in two waves of two, so at most four agents
run at once (two writers, one CI agent, one Fable agent).

Asked for by Yaksh on 2026-12-11. No new problems (content stays at 107). The work is making
what exists clearer, better checked, faster to test and better looking. **Order:** 16 → 17 → 18
→ 19 (each builds on the last); 20 and 21 don't depend on them and can go in any slot.
**Model per chunk** (Yaksh, 2026-12-11): Opus 5.5 unless the chunk names Fable 5.2. Run Fable as
one or two agents at a time (seven Opus writers at once already hit the 5-hour spend limit).

### Chunk 16: Statement style rule · Opus 5.5 · ✅ DONE 2026-12-11 (approved; now CONTENT.md §2 rules 2 and 7)
- Draft: `docs/brainstorming/statement-style.md`. Its rules: context in 2–3 sentences; no SQL in
  statements; order, rounding and NULLs in plain words, naming the columns; define, don't warn;
  keep every rule the tests check; SQL only in the last hint; length targets. It includes a
  worked rewrite of 0094 and two open points for Yaksh.
- After approval: move the rules into CONTENT.md §2 (replacing rules 2 and 7) and update the
  hint wording in CONTENT §2 rule 7.
- **Done when:** Yaksh approves and CONTENT.md says it. Approved 2026-12-11: the targets as drafted,
  and **a worked example in every statement**.

### Chunk 17: Rewrite every statement and its hints · Opus 5.5 (parallel writers) · ✅ DONE 2026-12-11 (logs in `docs/brainstorming/chunk17/`)
- All 107 `problem.md` files: only the statement body and `hints`. Data, tests, solutions,
  traps, titles and explanations are untouched, so the build gates hold as they are.
- Writers own disjoint blocks of problems, run 2–3 at a time. Each lists every rule it reworded
  or moved into the sample (input for chunk 18).
- Check: full build, unit, Chrome e2e; spot-read a sample of statements against the old ones.
- **Done when:** every statement meets the chunk 16 rules and the checks are green.

### Chunk 18: Hostile review of all 107 problems · **Fable 5.2** · ✅ DONE 2026-12-11 (findings and logs in `docs/brainstorming/chunk18/`)
- On the rewritten statements, look for: two readings that give different answers; correct
  answers the grader rejects (type, rounding, order, ties); wrong answers it accepts.
- Output: a findings list for Yaksh, ranked. Apply only what he approves (wording, a sample row,
  a new hidden test or trap).
- **Done when:** the list is reviewed and the approved fixes are live.

### Chunk 19: Trap hunting · Opus 5.5 for the script, **Fable 5.2** for the wrong answers · Hunt done 2026-12-12; fixes wait on Yaksh (`docs/brainstorming/chunk19/findings.md`)
- A script (`tools/`) runs a set of candidate wrong queries per problem against the hidden tests
  and reports any that pass. Fable writes 10–20 plausible mistakes per problem.
- A wrong query that passes means a missing test: add the test (and the trap file) so it fails.
- **Done when:** no candidate wrong answer passes, or each one that does is judged acceptable by
  Yaksh.

### Chunk 20: Faster CI and better tests · Opus 5.5 · ✅ Built 2026-12-11 (green locally; first real run to check)
- The last run took 37 min (the one before took 26 min); Chrome e2e takes about 6 min locally.
  Time each CI step, then cache (PGlite, Playwright browsers, compiled problems), parallelise or
  shard e2e, and drop duplicate work (the build re-run in tests).
- Look for test gaps the trap hunting doesn't cover (grader, engine restart, import links).
- **Done when:** CI is clearly faster, still green, and catches what it caught before.

### Chunk 21: UI made very good · **Fable 5.2** design critique, then Opus 5.5 builds
- **21a (Fable 5.2, read-only; spawn with the Agent tool's `model: "fable"`, which otherwise
  inherits the main chat's Opus 5.5):** screenshot every page of the **live site** in both themes (a
  Playwright script in the scratchpad, so it needs no local server) and write a ranked critique
  and a direction (layout, type, spacing, motion, the workspace) to
  `docs/brainstorming/ui-critique.md`. Yaksh picks what to do.
- 21a ✅ DONE 2026-12-11: `docs/brainstorming/ui-critique.md` (22 ranked items, 10 quick wins).
- **21b (Opus 5.5):** build the picked items over rounds of screenshots; update DESIGN.md; keep
  contrast and axe green. It touches `src/` and `e2e/`, so don't run it alongside chunk 20.
- **Done when:** Yaksh likes the result on the live site.

## Backlog (unordered)
Moved out on 2026-12-06 into the ordered Post-launch chunks: custom test cases (12b), the
content review (12c), more problems (10d+), slow but correct answers (12d). On 2026-12-09:
study plans (12e) and the editor extras (12f).
**Page-view counter** (chunk 12, deferred): GoatCounter or similar needs an account in Yaksh's
name, and the site says nothing leaves the browser; decide with him if he wants numbers. ·
**ML Atlas sitemap**: `ml-guide` has no `sitemap.xml`; if it gets one, add its line to the
personal site's root `robots.txt` next to SQL Atlas's. ·
**Mobile and tablet support** (layouts, touch editor, and a real-phone check of engine memory:
see `docs/spikes/engine.md` → Memory) ·
playground per domain · DML problems graded on table state (Yaksh: not now, 2026-12-10) ·
(bookmarks and notes, "explain this error", streak calendar moved to 12h–12j on 2026-12-10) ·
GitHub Discussions link per problem · **MySQL** (no in-browser engine: needs a hosted database,
which could cost money; or start with per-problem "In MySQL" notes; see
`docs/brainstorming/decisions.md`) · second dialect (DuckDB or SQLite) toggle · a pull
request template for new problems (the README already has the contribution guide) ·
(editor extras moved to chunk 12f).
