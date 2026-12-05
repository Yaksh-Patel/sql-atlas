# Architecture

Status of each decision: **Decided** (don't relitigate without a reason), **Proposed** (confirm in
the chunk named), **Open** (needs Yaksh).

## 1. Overview

```
repo
├── problems/<NNNN-slug>/          authored content (markdown + SQL)
├── tools/build-problems.ts        Node: validate → run in PGlite → compute expected → quality gates
├── src/lib/generated/…            (or static/data/) compiled JSON, git-ignored, built in CI
├── src/lib/engine/                Web Worker wrapper around PGlite
├── src/lib/grader/                result comparison (pure TS, shared by build and browser)
├── src/lib/progress/              ProgressStore interface + LocalProgressStore
└── src/routes/                    SvelteKit pages, all prerendered
```

At **build time**, Node loads every problem, runs the reference solution against every test
dataset in PGlite, stores the expected result, and fails the build on any quality-gate breach.
At **run time**, the browser loads PGlite in a Web Worker, loads a test dataset, runs the user's
query, and compares with the stored expected result. No server anywhere.

## 2. Front end: Proposed (confirm in chunk 3)

- **SvelteKit 2/3 with `adapter-static`**, TypeScript, `prerender = true` everywhere. Each problem
  gets its own HTML page (shareable links, search-engine friendly, no SPA-fallback hacks on Pages).
- Why Svelte over React: small runtime, built-in transitions and animation (the site should feel
  lively, like ML Atlas), simple stores for state. Why not ML Atlas's no-build vanilla JS: this site
  needs a build anyway (problem compilation, WASM bundling), and the workspace has a lot of
  interacting state (editor, panes, runs, progress).
- `paths.base` set from an env var so the same code serves `/sql-atlas/` on github.io and `/` on a
  custom domain.
- Editor: **CodeMirror 6** + `@codemirror/lang-sql` with `PostgreSQL` dialect and a per-problem
  `schema` object for autocomplete. Monaco is heavier and worse on mobile.
- Split panes: a small hand-written splitter (pointer events + keyboard arrows), not a library.

## 3. SQL engine: Proposed, verified by the chunk 1 spike

**PGlite** (`@electric-sql/pglite`, v0.6.x at planning time): real PostgreSQL compiled to WASM.

| Option | Dialect | Size (approx., spike measures) | Verdict |
|---|---|---|---|
| **PGlite** | PostgreSQL | a few MB gzipped | **First choice**: the interview dialect, real Postgres errors |
| DuckDB-WASM | DuckDB (Postgres-like) | larger | Fallback if PGlite fails the spike; analytics-friendly |
| sql.js | SQLite | ~1 MB | Smallest, but no `DATE_TRUNC`, `INTERVAL`, `FILTER`, weak dates |

The spike (chunk 1) must answer, with numbers, in `docs/spikes/engine.md`:
1. Cold load time and transfer size on a throttled connection; second visit (HTTP cache).
2. Running in a **Web Worker** (`PGliteWorker` or a hand-rolled worker).
3. **Per-test isolation**: fastest way to give each test dataset a clean database. Candidates:
   (a) `BEGIN; create + insert; run user query; ROLLBACK`; (b) one Postgres schema per test with
   `SET search_path`; (c) dump a loaded data dir once and clone it. Target: an 8-test submit in
   under 1.5 s on a mid-range laptop.
4. **Runaway queries**: does `statement_timeout` work in single-user WASM Postgres? If not, the
   main thread kills the worker after N seconds and re-initialises it. Measure re-init cost.
5. **Read-only**: block DDL/DML on graded problems (`SET TRANSACTION READ ONLY` after loading data,
   or a role without write grants). User SQL must not be able to break later tests.
6. **Multiple statements**: allow one statement (optionally with a trailing `;`); reject or
   explain more than one. Comments allowed.
7. Type mapping of results (numeric, bigint, date, timestamp, interval, boolean, NULL) into JS so
   the grader compares values, not driver artefacts.
8. Same results from PGlite in Node (build) and in the browser.

If PGlite fails 1, 3 or 4 badly, switch to DuckDB-WASM and update this section.

## 4. Problem format: Proposed (built in chunk 2)

```
problems/0004-second-highest-order/
├── problem.md         front matter + statement (markdown)
├── schema.sql         CREATE TABLE statements only (types, PKs)
├── tests/
│   ├── 01-sample.sql  INSERTs; test 01 is always the visible sample
│   ├── 02-ties.sql    each file starts with:  -- name: …   -- checks: …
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
hints:
  - Rank each customer's orders by amount.
  - What should happen when two orders tie for the highest amount?
added: 2026-12-20
```

Large test datasets (performance or "your join fans out" checks) may be **generated** by a
seeded script (`tests/09-large.gen.ts`, deterministic seed) instead of hand-written INSERTs.

Build output per problem: `{ meta, statementHtml, schema, starter, tests: [{ name, checks,
setupSql, expected: { columns, rows } }], solution, explanation }`, plus a small `index.json`
(meta only) for the list page. Hidden tests ship to the browser too (see §6).

## 5. Grading: Proposed (built in chunk 2, unit-tested)

The grader is a pure function `compare(user, expected, opts) → { pass, reason, diff }`, shared by
the build script and the browser.

1. **Columns**: counts must match. Names ignored unless `compare_column_names` (then
   case-insensitive).
2. **Values** normalised before comparison: numbers compared numerically (`2` = `2.0` =
   `2.000`) with `float_tolerance`; bigint and numeric as decimal strings to avoid float loss;
   dates and timestamps as ISO strings; booleans; `NULL` equals `NULL`. Text exact (case and
   whitespace count).
3. **Rows**: compared as a multiset when `ordered: false`; in sequence when `ordered: true`.
4. **Reason** in plain words for the first difference: wrong column count, wrong row count,
   missing rows, extra rows, value mismatch (row, column), wrong order.
5. Limits: stop reading after 10,000 rows (an answer that big is wrong anyway), per-test timeout
   (starting value 3 s, set by the spike).

**Run** = sample test only. **Submit** = all tests, stop at the first failure (LeetCode style),
report `k/N passed`.

## 6. Honest limits of a static site

- Hidden tests and solutions are in the public repo and the shipped JSON. Anyone determined can
  read them. Fine for a practice site with no leaderboard. If a leaderboard or certificates ever
  happen, grading has to move to a server (Phase 3, not planned).
- "Runtime" shown is browser time, useful only as a rough signal; no percentile rankings.

## 7. Progress storage (no sign-in): Proposed (built in chunk 8)

All access goes through one interface so cloud sync can slot in later:

```ts
interface ProgressStore {
  get(slug): ProblemProgress | undefined
  all(): Record<string, ProblemProgress>
  recordRun(slug, code): void
  recordSubmit(slug, code, verdict): void      // sets attempted / solved
  saveDraft(slug, code): void                  // debounced by caller
  getDraft(slug): string | undefined
  export(): ProgressFile
  import(file: ProgressFile): MergeReport
  subscribe(cb): Unsubscribe                   // UI reactivity + cross-tab sync
}
```

- **Where**: `localStorage` (synchronous, plenty for this: a few KB per problem). Keys
  namespaced and versioned: `sql-atlas:v1:progress` (statuses, timestamps, counters),
  `sql-atlas:v1:draft:<slug>` (one key per draft so typing doesn't rewrite the whole blob),
  `sql-atlas:v1:subs:<slug>` (last 20 submissions), `sql-atlas:v1:prefs` (theme, pane sizes, font size,
  last filters). Never rename the prefix after launch; it would orphan everyone's progress.
- **Why namespacing matters**: `yaksh-patel.github.io/sql-atlas` shares an origin, and so a
  `localStorage`, with the personal site and ML Atlas.
- **Cross-tab**: listen to the `storage` event so two open tabs agree.
- **Durability**: call `navigator.storage.persist()` after the first solve (Chrome/Firefox may
  grant it). Safari can delete script-written storage for a site not visited in 7 days (installed
  home-screen web apps are exempt), which is why export/import and the transfer link exist.
- **ProblemProgress**: `{ status: 'attempted'|'solved', firstSolvedAt?, lastAttemptAt,
  runs, submits, bestCode? }`.
- **Merge rule** (used by import now and by sync later): solved beats attempted; earliest
  `firstSolvedAt`; latest `lastAttemptAt`; counters take the max; drafts keep the newer one.
- **Schema migrations**: a `version` field and a `migrate()` step on load; never silently drop data.

## 8. Deploy: Proposed (built in chunk 3)

- Public repo `Yaksh-Patel/sql-atlas` → GitHub Actions (`actions/deploy-pages`) on push to `main`:
  install, `build-problems` (with quality gates), unit tests, `vite build`, upload `build/`.
- Live at `https://yaksh-patel.github.io/sql-atlas/` until the domain move.
- PRs and branches run the same checks without deploying.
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

- **Vitest**: grader (many small cases: NULLs, numeric formats, order), merge rules, store
  migrations, filter logic, problem-format validation.
- **Build gates**: `tools/build-problems.ts` runs on every CI build (see `CONTENT.md` §4).
- **Playwright**: list filtering, solve a problem end to end (type, run, submit, accepted,
  status shows on list after reload), wrong answer shows the diff, timeout recovery, mobile
  viewport, light/dark screenshots.
- Lighthouse budget checked in chunk 11: list page LCP < 2 s; engine loads after first paint.
