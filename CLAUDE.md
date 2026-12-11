# SQL Atlas: project context

> Name decided 2026-12-05. Repo `Yaksh-Patel/sql-atlas`, live at yaksh-patel.github.io/sql-atlas.
> Under git on `main`. A sibling of ML Atlas (`Yaksh-Patel/ml-guide`).
> Stage explicit paths, never `git add -A`.

A free, public SQL practice site in the style of LeetCode / DataLemur: a filterable problem list,
and a problem page with the question on the left and an editor plus results on the right. Each
answer is graded against several hidden test datasets. No sign-in needed; progress lives in the
browser. **Desktop browsers only for now** (≥ 1024 px; no mobile layouts). Hosted on GitHub Pages;
a custom domain and optional sign-in come later (Phase 2).

## The one architectural rule

**Everything runs in the browser. There is no server.**

```
problem folder (md + sql) → build script (Node + PGlite) computes expected outputs → static JSON
browser: PGlite (Postgres in WASM, in a Web Worker) runs the user's SQL on each test dataset → grader compares
```

The same engine (PGlite) computes expected answers at build time and runs user answers in the
browser, so the two can never disagree on dialect.

## Stack (engine confirmed by the chunk 1 spike; framework confirmed in chunk 3)

- **SvelteKit 3 + adapter-static**, TypeScript, every route prerendered, `trailingSlash: always`,
  base path from `BASE_PATH`. Links: `` `${resolve('/about')}/` `` (Kit 3 `resolve`, plus the slash).
  Deployed by GitHub Actions (`.github/workflows/deploy.yml`).
- **PGlite** (`@electric-sql/pglite`, exact version pinned) in one module Web Worker per tab.
  Dialect: **PostgreSQL**. Engine rules: ARCHITECTURE §3 (spike: `docs/spikes/engine.md`).
- **CodeMirror 6** + `@codemirror/lang-sql` (PostgreSQL dialect, schema-aware autocomplete).
- Tests: **Vitest** (grader, store, build pipeline, filters) and **Playwright** (`e2e/`, in the
  installed Google Chrome).
- Progress: pages import `progress` from `src/lib/progress/index.ts` (localStorage store, `local.ts`;
  rules in `merge.ts`). Read it only after mount (prerendered HTML has no progress).
- Theme: copied from yaksh-patel.github.io / ML Atlas. Tokens in `src/lib/styles/tokens.css`
  (contrast-tested); rules in `docs/DESIGN.md`.

## Non-negotiables

1. Every problem passes the quality gates in `docs/CONTENT.md` (reference passes, every trap
   fails at least one test, output is deterministic) or the build fails.
2. Problems, data and domains are **original**. Never copy a LeetCode, DataLemur or
   StrataScratch problem, and never claim a problem was "asked at <company>".
3. No employer data, schemas, names or tools in this repo. It is public.
4. Local storage keys are namespaced (`sql-atlas:v1:…`). The github.io origin is shared with the
   personal site and ML Atlas.
5. Progress goes through the `ProgressStore` interface only, so cloud sync can be added later
   without touching UI code.
6. User SQL never runs on the main thread. A runaway query must be killable (worker restart:
   `statement_timeout` does not work in WASM).
7. Results are read as Postgres text in a UTC session, never through the driver's `Date` or
   number parsers (they shift timestamps into the browser's timezone).
8. No secrets in this folder. Phase 2 keys live in `~/.sql-atlas/` or in CI secrets.

## Where things are

- `STATUS.md`: handoff log. **Read first**; it names the current chunk. The full v1 log (Done
  entries, every batch's judgment calls, coverage tables) is in `docs/archive/STATUS-v1.md`.
- `docs/PLAN.md`: the chunked plan. **Read only the current chunk.** Phase 2 (domain, sign-in;
  parked) is in `docs/PLAN-2.md`.
- `docs/PRODUCT.md`: pages, layout, filters, behaviour.
- `docs/ARCHITECTURE.md`: engine, grading, problem format, storage, deploy, Phase 2.
- `docs/CONTENT.md`: taxonomy and how to write a problem and its tests.
- `docs/DESIGN.md`: theme tokens and layout rules.
- `docs/brainstorming/`: names, decisions log, open questions.
- `problems/`: content (`_taxonomy.yaml`, `_domains/`, `_plans.yaml` study plans, `NNNN-slug/`). `tools/build-problems.ts`
  compiles it (`npm run build:problems -- --check --matrix` while writing problems).
- `src/lib/editor/` (function catalogue, hover, completions, formatter, shortcut list) feeds
  `src/lib/components/SqlEditor.svelte`; `src/lib/stats.ts` summarises progress for home and
  `/progress`.
- `src/lib/errors/explain.ts`: the "explain this error" catalogue (rules + sample queries, tested in PGlite).
- `src/lib/engine/session.ts` (engine rules, shared by build and browser), `engine/worker.ts` +
  `engine/client.svelte.ts` (browser engine: queue, deadline, restart; ARCHITECTURE §3),
  `src/lib/grader/compare.ts` (grader), `src/lib/problems/types.ts` (compiled JSON shape).

## Session ritual

Read STATUS → read the current chunk in PLAN → work (Opus 5.5, or Fable 5.2 where the chunk names it) → verify →
update STATUS → commit by explicit paths → `/clear`.
