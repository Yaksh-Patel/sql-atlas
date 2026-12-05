# Status

**Current chunk:** 1, Engine spike (`opus`). Read `docs/PLAN.md` → Chunk 1 and
`docs/ARCHITECTURE.md` §3.

**Where things stand (2026-12-05):** chunk 0 done. Planning only, no code yet. Repo pushed to
`git@github.com:Yaksh-Patel/sql-atlas.git` (public, `main`).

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
