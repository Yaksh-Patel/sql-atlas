# Status

**Current chunk:** 3, App skeleton, theme, deploy (`sonnet`). Needs Yaksh at the end (enable
Pages). Read `docs/PLAN.md` → Chunk 3, `docs/DESIGN.md` and ARCHITECTURE §2 and §8.

**Where things stand (2026-12-05):** chunks 0–2 done. PGlite is the engine (spike:
`docs/spikes/engine.md`). The project is scaffolded (SvelteKit 3, Svelte 5, Vitest, adapter-static;
placeholder page only). `npm run build:problems` compiles the 3 pilot problems into
`static/data/` (git-ignored) through all quality gates; `npm test` = 72 tests green;
`npm run check` clean. Spike code in `spikes/engine/` is still there for chunk 6 to copy the
worker from.

**Decided 2026-12-05 (Yaksh): desktop only for now** (window ≥ 1024 px; phones get a notice).

**Risks carried forward:** engine memory ~400 MB per tab (desktop Safari/Firefox check, chunk 11); GitHub Pages
compression of `.wasm`/`.data` unverified (chunk 3; jsDelivr fallback tested).

**Decided 2026-12-05 (Yaksh):**
- Name **SQL Atlas**, repo `sql-atlas`, storage prefix `sql-atlas:v1:`.
- Licence MIT for code (`LICENSE`), CC BY 4.0 for `problems/` (`LICENSE-CONTENT`).
- PostgreSQL only for v1.
- No domain for now; launch on github.io and migrate progress later (chunk 13).

**Waiting on Yaksh:** nothing until chunk 3 (enable Pages: Settings → Pages → Source: GitHub
Actions).

**Machine move:** Yaksh is leaving the current Mac in a few weeks. Everything needed to continue
is in this repo; see README → *Continue on a new machine*. Nothing lives outside the repo yet
(no keys, no local data).

---

## Log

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
