# Status

**Current chunk:** 4, Problem list + filters (`sonnet`). Read `docs/PLAN.md` → Chunk 4 and
`docs/PRODUCT.md` → Problem list.

**Where things stand (2026-12-05):** chunks 0–3 done. **Live at
https://yaksh-patel.github.io/sql-atlas/**; every push to `main` redeploys. PGlite is the engine
(spike: `docs/spikes/engine.md`). The site shell exists: theme tokens (contrast-tested), self-hosted
fonts, no-flash theme with toggle, header, footer, home placeholder, About, 404, and "coming soon"
stubs for Problems and Progress. `npm run build` = problems + site; CI builds, tests and deploys
on `main`. `npm test` = 147 tests green; `npm run check` clean. Spike code in `spikes/engine/` is
still there for chunk 6 to copy the worker from (its `node_modules` has `playwright-core`, used for
screenshot checks).

**Decided 2026-12-05 (Yaksh): desktop only for now** (window ≥ 1024 px; phones get a notice).

**Risks carried forward:** engine memory ~400 MB per tab (desktop Safari/Firefox check, chunk 11);
engine download ≈ 5.3 MB gzipped from Pages on a first visit (chunk 6: load early, show progress,
cache).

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
