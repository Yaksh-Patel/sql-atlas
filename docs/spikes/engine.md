# Engine spike (chunk 1): PGlite in the browser

Run 2026-12-05. Code in `spikes/engine/` (see its README to re-run).

## Verdict: **GO with PGlite.**

PGlite 0.6.1 (PostgreSQL **19.0**) meets every requirement. Grading is ~100× faster than the
target. Two risks found and solved: `statement_timeout` never fires (kill the worker instead),
and timestamps come back in the browser's timezone with the default parsers (read everything as
text). One cost to watch: **memory, about 400 MB per engine**, so the site runs one engine per
tab and never a standby.

## Setup

Apple M2 Pro, 16 GB · Chrome 158 headless via `playwright-core` 1.65 · Node 26.5 · Vite 8.4.
Test data: 8 test datasets of 3 tables (customers, products, orders) × 50 rows; the 8th has
5,000 orders. User query: a CTE + 2 joins + GROUP BY + `DENSE_RANK()` window (a typical Medium).
Files served gzipped with `cache-control: max-age=600`, like GitHub Pages.

"Slow device" numbers come from Chrome CPU throttling on the main thread. **CDP CPU throttling
does not apply to Web Workers** (the worker numbers didn't change at 4×), so the throttled runs
execute the identical steps on the page thread as a proxy.

## Answers

### 1. Load size and time

| File | Raw | gzip | brotli |
|---|---|---|---|
| `pglite.wasm` | 9.47 MB | 3.38 MB | 2.65 MB |
| `pglite.data` (Postgres share files) | 6.30 MB | 1.86 MB | 1.07 MB |
| `initdb.wasm` | 0.30 MB | 0.13 MB | 0.11 MB |
| worker JS (PGlite bundled) | 0.52 MB | ~0.15 MB | |
| **Total engine download** | **16.6 MB** | **≈ 5.5 MB** | **≈ 3.9 MB** |

Time until the engine is ready (worker up, PGlite started, 8 test schemas loaded):

| Network | Cold (empty cache) | Second visit (HTTP cache) |
|---|---|---|
| Unthrottled (localhost) | 1.4 s | 0.8 s |
| 10 Mbps, 40 ms | 5.3 s | 0.8 s |
| Slow 4G (1.6 Mbps, 150 ms; Lighthouse mobile) | **28.9 s** | |

Slow 4G is dominated by download. Mitigations, all for chunk 6: start the download as soon as a
problem page opens (the user reads the question meanwhile); show progress; cache the engine
across visits. Engine start alone by CPU speed (files cached):

| CPU | Engine start | Load 8 tests |
|---|---|---|
| 1× (M2 Pro) | 0.46 s | 37 ms |
| 2× (mid-range laptop) | 0.86 s | 71 ms |
| 4× | 1.9 s | 158 ms |
| 6× (low-end phone) | 2.9 s | 246 ms |

**Hosting the files:** *Update 2026-12-05 (chunk 3, first deploy): GitHub Pages gzips both
(`pglite.wasm` 3.42 MB, `pglite.data` 1.85 MB), no brotli, `max-age=600`. See ARCHITECTURE §8.*
Before that check, whether GitHub Pages gzips `.wasm` and `.data` (served as
`application/octet-stream`) was **not verified**. sql.js.org (GitHub Pages) does gzip `.wasm`, but it sits behind Cloudflare. Check
on the first deploy (chunk 3). Tested fallback: jsDelivr serves the same npm files **brotli
(3.0 + 1.7 MB), CORS `*`, `max-age=31536000, immutable`**: smaller and cached far longer than
GitHub Pages' 10 minutes. If Pages sends them uncompressed, load from
`cdn.jsdelivr.net/npm/@electric-sql/pglite@<exact version>/dist/` instead.

### 2. Worker

A **hand-rolled module worker** with plain `PGlite` inside works (Vite: `optimizeDeps.exclude`
PGlite, `worker.format: 'es'`; the package exports `pglite.wasm`, `initdb.wasm`, `pglite.data`
for `?url` imports). `PGliteWorker` is the wrong tool: it shares one database across tabs with
leader election, so one tab's runaway query would block another, and we need `terminate()`.
The page stays at 60 fps while the worker spins (121 frames in 2 s). No cross-origin isolation
needed.

### 3. Per-test isolation

| Strategy | 8-test submit (Node) |
|---|---|
| (a) Fresh load per test inside `BEGIN … ROLLBACK` | 45–61 ms |
| **(b) Every test preloaded into its own schema `t0…t7`; per test `BEGIN READ ONLY; SET LOCAL search_path TO tN; …; ROLLBACK`** | **6–12 ms** (preload once: 35 ms) |
| (c) `clone()` a loaded database per test | 104–131 ms per test |

**Decision: (b).** In the browser worker: submit **9–17 ms** (per test ≈ 0.7 ms, 3.8 ms for the
5,000-row one); Run (sample only) **≈ 1 ms**. At 6× CPU: submit **58–79 ms**. Target was
1.5 s. Load the problem's schemas when the page opens; reload only when the problem changes.

### 4. Runaway queries

**`statement_timeout` does not work** in single-user WASM Postgres: `pg_sleep(5)` with a 1 s
timeout ran 5 s, `count(*)` over `generate_series(1, 1e9)` and a 10¹⁰-row cross join hung until
killed at 25 s. WASM gets no timer signals, so Postgres never checks for cancellation.

**Decision:** the main thread times out (3 s to start with), `terminate()`s the worker and starts
a new one. Measured recovery after the kill:

| Restart method | Time |
|---|---|
| Plain (files from HTTP cache) | 560–630 ms |
| Main thread passes precompiled `WebAssembly.Module`s + `fsBundle` | ~500 ms |
| **Boot from a data dir the first worker dumped (`dumpDataDir`)** | **~290 ms** |

Totals: runaway `generate_series` → 3.0 s timeout → ready again; cartesian join → recovered in
3.5 s; the next query returned the right answer each time.

**Data-dir trick (decided):** the first boot runs `initdb` (no extra download). Right after
`init`, the worker dumps its clean data directory (`dumpDataDir('none')`: **37 ms**, 40.6 MB;
`'gzip'`: 269 ms, 4.4 MB) **before** loading test schemas. Restarts boot from it with
`loadDataDir` (init ~170 ms instead of ~650–1250 ms). Keep it gzipped (compress off the
critical path, e.g. `CompressionStream`) and store it in Cache Storage keyed by the exact PGlite
version so later visits skip `initdb` too. Shipping a prebuilt data dir instead was rejected: it
is another 4.3 MB download.

### 5. Read-only

Inside `BEGIN READ ONLY`, all 14 attacks failed to change the data: `DROP TABLE`, `UPDATE`,
`DELETE`, `TRUNCATE`, `ALTER`, `INSERT`, `CREATE TEMP TABLE`, `COMMIT; DELETE …`, `COMMIT`
alone, `WITH d AS (DELETE … RETURNING *) SELECT …`, `DO $$ … DELETE … $$`,
`SET transaction_read_only = off`, `set_config('transaction_read_only','off',true)` ("must be set
before any query"), `SET search_path`. The session `search_path` was unchanged afterwards
because the harness uses `SET LOCAL`. Note: this is a practice sandbox in the user's own
browser, so the goal is "a mistake can't break the next test", not security.

### 6. Multiple statements

`query()` uses the extended protocol, which Postgres limits to one statement:
`SELECT 1; SELECT 2` → *"cannot insert multiple commands into a prepared statement"*. Trailing
`;`, `;;`, comments and block comments are fine. Empty input or only a comment returns zero rows
(UI should say "Write a query first").

User SQL runs as `DECLARE user_q NO SCROLL CURSOR FOR <sql>` then `FETCH FORWARD 10001`:
- caps rows read: 10,001 rows from a 25M-row cross join in 23 ms, no memory blow-up;
- keeps the user's `ORDER BY` (unlike wrapping in a subquery);
- only accepts `SELECT`/`VALUES`/`WITH … SELECT`; anything else is a syntax error at the first
  word ("syntax error at or near "DROP"") or "DECLARE CURSOR must not contain data-modifying
  statements". The UI should check the first keyword and say "Only SELECT queries are graded".
- **Error positions shift** by the prefix (36 characters): subtract it before showing line/column.

### 7. Types

Default parsers are **unsafe for grading**: `timestamp` (no time zone) becomes a JS `Date` in the
browser's local zone (`2024-12-31 23:59:59.5` came back as `18:29:59.5Z` in IST), `bigint` is a
`BigInt` (not JSON-serialisable), `numeric` is a string, `date` a midnight `Date`.

**Decision:** register an identity parser for every `pg_type` OID, use `rowMode: 'array'`, and
set `TimeZone = 'UTC'`, `DateStyle = 'ISO, YMD'`, `IntervalStyle = 'postgres'` at start. Every
value arrives as Postgres's own text (`"9007199254740993"`, `"12.50"`,
`"2024-12-31 23:59:59.5"`, `"t"`, `"1 day 02:03:04"`, `"{1,2}"`, `null`) with its column's type
OID. The grader normalises by OID (numbers compared numerically from the text, booleans `t/f`,
everything else as text). The result table shows the same text, like `psql`.

Also seen: `1.0/3` → `0.33333333333333333333` (numeric, 20 dp), `5/2` → `2` (integer division:
a good trap), `0.1::float8 + 0.2` → `0.30000000000000004`. Problems that compute ratios should
ask for `ROUND(…, 2)` and set a tolerance.

### 8. Node vs browser parity

Same procedure in Node (build time) and the browser worker: the types row and all 8 test
results were **byte-identical**.

## Memory (the open risk)

Chrome renderer resident memory, measured with `ps`:

| Engine configuration | Added memory |
|---|---|
| Default (`initdb` at boot) | +659 MB |
| Boot from data dir | +493–542 MB |
| **Data dir + `shared_buffers=16MB` + `max_connections=5`** | **+409–423 MB** |
| Two engines (hot standby) | +1,130 MB, rejected |

`initialMemory` below the 128 MB default **hangs** startup (32 and 64 MB tried): don't set it.
Start parameters must include PGlite's defaults (passing `startParams` replaces them); the
full list is in `spikes/engine/main.js` (`selfDump`).

~400 MB is fine on desktop. **Unverified in desktop Safari and Firefox** (only Chrome here):
checked in chunk 11. **Phones are out of scope for now** (Yaksh, 2026-12-05: desktop only).
If mobile support is added later, test real phones first; options if tabs crash: free the
engine when the tab is hidden, or keep phones read-only.

## What this changes in the plan

- ARCHITECTURE §3: Decided; engine design written there.
- Chunk 3: verify GitHub Pages compression of `.wasm`/`.data`; else load from jsDelivr. *Done: Pages gzips both.*
- Chunk 6: build the engine as specified (worker, schema-per-test, cursor, text values,
  timeout + restart from dumped data dir, first-keyword check, error-position shift).
- Chunk 11: engine and memory check in desktop Safari and Firefox (phones out of scope).
