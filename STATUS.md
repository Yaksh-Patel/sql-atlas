# Status

**Current chunk:** 2, Problem format, build pipeline, grader (`sonnet`; grader rules reviewed on
`opus`). Read `docs/PLAN.md` → Chunk 2, ARCHITECTURE §3–5 and `docs/CONTENT.md` §4.

**Where things stand (2026-12-05):** chunks 0–1 done. Engine spike says **GO with PGlite**
(`docs/spikes/engine.md`): submit of 8 tests ≈ 10–20 ms, runaway queries handled by killing the
worker (`statement_timeout` doesn't work), values read as text in UTC. Spike code kept in
`spikes/engine/` for chunk 6 to copy from. No app code yet.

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
