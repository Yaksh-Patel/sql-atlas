# Decisions log

Newest at the bottom. Each entry: date, decision, why, who.

## 2026-12-05: Scoping (Claude, from Yaksh's brief)

| Decision | Status | Why |
|---|---|---|
| Static site, no backend in v1 | Decided (Yaksh) | Host on GitHub Pages for now |
| No sign-in needed; progress in the browser | Decided (Yaksh) | Low friction |
| Optional sign-in + sync later, with a custom domain | Decided (Yaksh), Phase 2 | Cross-device progress |
| Theme from the personal site / ML Atlas | Decided (Yaksh) | One family of sites |
| SQL runs in the browser via **PGlite** (PostgreSQL in WASM) | Proposed, confirm in chunk 1 | Real Postgres, the interview dialect; same engine at build time and run time |
| **SvelteKit** static, TypeScript, CodeMirror 6 | Proposed, confirm in chunk 3 | Per-problem prerendered pages, small runtime, built-in motion |
| `localStorage`, namespaced `sql-atlas:v1:` | Proposed, confirm in chunk 8 | Simple, synchronous; shared github.io origin needs a prefix |
| Export / import / transfer link before sign-in exists | Proposed | Safari can wipe storage after 7 days without a visit |
| Trap solutions that must fail, plus determinism check, as build gates | Proposed | "Varied and good test cases" made enforceable |
| Supabase for Phase 2 auth + sync | Proposed, decide in chunk 14 | Free tier, Postgres + RLS; Firebase is the alternative |

## 2026-12-05: Domain timing (Yaksh)

**Launch on github.io; no domain for now.** Yaksh accepted that moving to a custom domain later
leaves browser progress behind on the github.io origin. Consequence: chunk 13 must ship a
progress migration (ARCHITECTURE §9, option 2), not just a DNS change. The export/import and
transfer link in chunk 8 are the fallback.

## Open (for Yaksh, chunk 0)

1. **Name** (see `names.md`).
2. ~~Domain timing~~: decided above.
3. ~~Licence~~: decided below.
4. ~~Dialect~~: decided below.

Nothing open.

## 2026-12-05: Engine spike (chunk 1, Claude)

- **PGlite confirmed** (0.6.1 = PostgreSQL 19.0). Full numbers in `docs/spikes/engine.md`.
- Isolation: one schema per test, read-only transaction, server-side cursor (≈ 10–20 ms per
  8-test submit).
- `statement_timeout` doesn't work in WASM → kill the worker after 3 s, restart from a data dir
  the first worker dumped (~0.3 s).
- All values read as Postgres text with UTC session settings (default parsers shift timestamps
  into the browser's timezone).
- Memory ~400 MB per engine → one engine per tab, no standby.
- If GitHub Pages doesn't gzip the engine files, serve them from jsDelivr.

## 2026-12-05: Name and licence (Yaksh)

- **Name: SQL Atlas.** Repo `Yaksh-Patel/sql-atlas` (public), live at
  `yaksh-patel.github.io/sql-atlas/`. Storage prefix `sql-atlas:v1:`. Folder renamed from the
  working name `sql-challenges`.
- **Licence: MIT for code** (`LICENSE`), **CC BY 4.0 for problem content** (`LICENSE-CONTENT`,
  covers `problems/`). Reuse is allowed with credit.
- **Dialect: PostgreSQL only for v1** (no objection to the recommendation). A second dialect
  stays in the backlog.
- **Repo created**: `git@github.com:Yaksh-Patel/sql-atlas.git`, public.

## 2026-12-05: Desktop only for now (Yaksh)

- v1 supports **desktop browsers only** (Chrome, Edge, Firefox, Safari; window ≥ 1024 px).
  Narrower screens get a "built for desktop" notice; no mobile layouts.
- Drops the phone memory check and mobile layouts from v1; both moved to the backlog.

## 2026-12-05: MySQL parked in the backlog (Yaksh)

- **PostgreSQL stays the only dialect.** MySQL goes to the backlog, to think about later.
- Why it isn't simple: the site has no server, and (as far as known) no maintained build runs
  real MySQL in a browser, so MySQL would need a hosted database, which **could cost money** and
  breaks the "everything in the browser" rule. Every problem would also need a MySQL reference
  solution and traps, with expected outputs checked on both engines.
- Cheaper idea for later: per-problem "In MySQL" notes where answers differ (date functions,
  `ILIKE`, string concatenation, no `FULL OUTER JOIN`).
- Context: LeetCode defaults to MySQL and HackerRank offers it; DataLemur is PostgreSQL only.
  DuckDB and SQLite run in the browser but add little over PostgreSQL for interview queries.

## 2026-12-05: Pages hosting cost (checked)

- GitHub Pages and Actions are free for public repos. Limits that matter: 1 GB per published
  site, ~100 GB/month soft bandwidth. The build is ~33 MB, including a ~16 MB never-downloaded
  second copy of the engine files in the worker bundle (ARCHITECTURE §3 "As built").
