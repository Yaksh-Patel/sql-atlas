# Content guide

How problems are organised and written, and the rules every test suite must meet. The quality
of the test cases is the product: a problem that accepts a wrong answer is worse than no problem.

## Contributing a problem

Each problem is a folder of plain files:

```
problems/0041-your-problem-slug/
  problem.md        front matter (id, slug, title, difficulty, categories, domain, hints) + the question
  schema.sql        CREATE TABLE statements, no data
  tests/01-sample.sql, 02-….sql   one dataset per test, starting with "-- name:" and "-- checks:" lines
  solution.sql      the reference answer
  alt/*.sql         other correct approaches (optional, each starts with a "-- " note)
  traps/*.sql       wrong answers the tests must catch (aim for 3–6)
  explanation.md    Approach / Common mistakes / In an interview
```

This guide has the rules: originality (no problems copied or
paraphrased from other sites, no real company names), how to write the statement, the test-case
checklist, and the gates. Write the problem, then run
`npm run build:problems -- --check --matrix` until it passes and every trap is caught by a
hidden test, not only the sample. `problems/_taxonomy.yaml` lists the topics and
`problems/_domains/` the house style of each fictional company.

After adding a problem, update the README too:

1. `npx tsx tools/readme-images.ts` redraws its charts and counts. `npm test` fails until you do.
2. `npx tsx tools/readme-shots.ts` retakes its screenshots; the list pictures show the number of
   problems. It uses the live site, so run it after the new problem is deployed. To do it before,
   run `npm run build` and `npm run preview`, and add the preview's address to the command:
   `npx tsx tools/readme-shots.ts http://localhost:4173/`.

## 1. Taxonomy

### Difficulty

| Level | Meaning | Typical size |
|---|---|---|
| **Easy** | One idea: filter, aggregate, a single join, a simple CASE | 1 table or 1 join, < 10 lines |
| **Medium** | Two or three ideas combined: join + group + having, a window function, a CTE, date bucketing | 2–3 tables, 10–25 lines |
| **Hard** | A pattern you have to recognise: gaps and islands, sessionisation, cohorts/retention, recursive CTEs, median/percentiles, multi-step funnels | 25+ lines or a non-obvious trick |

### Categories (concepts; a problem has 1–4)

| Slug | Label |
|---|---|
| `filtering` | Filtering & sorting |
| `aggregation` | Aggregation & GROUP BY |
| `having` | HAVING |
| `joins` | Joins |
| `self-joins` | Self-joins |
| `anti-joins` | Anti-joins & NOT EXISTS |
| `subqueries` | Subqueries |
| `ctes` | CTEs |
| `recursive-ctes` | Recursive CTEs |
| `window-functions` | Window functions |
| `ranking` | Ranking & top-N |
| `running-totals` | Running totals & moving averages |
| `lag-lead` | LAG / LEAD |
| `case-when` | Conditional logic (CASE) |
| `nulls` | NULL handling |
| `dates` | Dates & times |
| `strings` | String functions |
| `set-ops` | UNION / INTERSECT / EXCEPT |
| `pivoting` | Pivoting & conditional aggregation |
| `dedup` | Deduplication |
| `gaps-islands` | Gaps & islands |
| `cohorts` | Cohorts & retention |
| `funnels` | Funnels & conversion |
| `percentiles` | Medians & percentiles |
| `data-cleaning` | Data cleaning |
| `json` | JSON (`jsonb` columns: `->>`, casts, `jsonb_array_elements`; added 2026-12-06) |

Kept in one file (`problems/_taxonomy.yaml`, chunk 2); the build fails on an unknown slug.

### Domains (fictional datasets; a problem has exactly 1)

E-commerce (orders, customers, products, returns) · Product analytics (events, sessions,
signups) · Finance (accounts, transactions, loans) · HR (employees, departments, salaries) ·
Streaming (users, titles, plays) · Logistics (shipments, warehouses, drivers) · Healthcare
(appointments, providers) · Gaming (players, matches) · Social (posts, follows, likes) ·
Marketing (campaigns, clicks, spend).

Each domain has a short "house style" (table names, column naming, realistic value ranges) in
`problems/_domains/<domain>.md`, so problems in one domain feel like one company. Every problem
still declares its own tables; nothing is shared at run time.

## 2. Writing a problem

1. **Original.** Invent the scenario. Don't paraphrase a problem from LeetCode, DataLemur,
   StrataScratch, HackerRank or a book. Generic patterns ("second-highest salary") are fair game
   as ideas, but the wording, tables and data must be new. No real company names or "asked at"
   claims. No employer data or schemas.
2. **Statement** (style approved by Yaksh 2026-12-11; the reasons and a worked rewrite are in
   `docs/brainstorming/statement-style.md`). A solver reads it in about a minute and knows
   exactly what to return, without being told how to write it.
   - **Shape:**
     - context in 2–3 sentences (who wants the answer and why);
     - data notes, only for facts the schema and sample don't show and that change the answer;
     - the task in one sentence;
     - **one worked example**: a small concrete case and its answer ("275 clicks over 15,500
       impressions is 1.77"), placed where the rule it shows is defined;
     - the output table (columns in order, name and meaning) plus one line on grain and order.
   - **No SQL.** Names in backticks are fine: tables, columns, output columns, literal values.
     Clauses, expressions, functions and operators are not (`ORDER BY …`, `ROUND(…)`, `NULLIF`,
     `INTERVAL '30 days'`, `<=`, `::date`). Say it in words.
   - **Order in words, naming the columns:** "Order by `revenue`, highest first, then by
     `product_id`" (and set `ordered: true`), or "Row order doesn't matter".
   - **Rounding, NULLs and types in words:** "rounded to 2 decimal places"; "blank (NULL) when the
     campaign was never shown". Name the output **type** wherever a natural answer could print
     differently ("a date, not a timestamp"). Dates, timestamps, intervals and text compare as
     exact Postgres text. Numbers compare by value (`2` = `2.0`), so say how to round, not how
     many zeros to print.
   - **Define, don't warn:** say what the answer means. Don't name the trap ("not the average of
     the daily rates") or the technique ("use a LEFT JOIN"). Warnings belong in the hints and
     the explanation.
   - **Precise first:** every rule the hidden tests check stays, in words or shown in the
     sample: windows and their edges, tie-breaks, what counts and what doesn't.
   - **Length targets** (words, output table included): Easy about 150, Medium about 200, Hard
     about 280. A problem may run over rather than drop a rule.
3. **Ambiguity check**: if two reasonable readings give different answers, the statement is
   wrong, not the solver. Fix the wording or pin it with an example in the sample.
4. **Sample data** (test 01): 8–20 rows per table, realistic values, and enough to show the
   tricky part exists (e.g. one tie), without giving the full solution away.
5. **Reference solution**: clear, idiomatic Postgres. Add `alt/` solutions for the common other
   correct approaches (window vs subquery), so tests never punish a valid style. Each alt and
   trap starts with a `-- ` line saying what it does (an alt's is shown to users as its note).
6. **Traps** (`traps/*.sql`): the wrong answers people actually write: `COUNT(*)` vs
   `COUNT(col)`, `INNER` where `LEFT` is needed, `RANK` vs `DENSE_RANK` vs `ROW_NUMBER`, `WHERE`
   instead of `HAVING`, `NOT IN` with a NULL in the subquery, `BETWEEN` on timestamps missing the
   last day, integer division, a join that fans out and double-counts. Aim for 3–6 per problem.
7. **Hints**: 1–3, from a nudge to almost the answer. The earlier hints are words only (names in
   backticks are fine). **Only the last hint may show SQL**: the line or two that carry the idea,
   never the whole query.
8. **Explanation**: the approach, why the traps fail, and one "in a real interview, mention…"
   note where relevant. The Solution tab already shows the full reference query right above the
   explanation (with Copy to editor), so **never repeat the whole query**: quote only the line
   or two that carry the idea (the `DENSE_RANK() OVER (…)`, the `COALESCE`, the anti-join
   condition) in a ```` ```sql ```` block. Decided by Yaksh, 2026-12-06. Sections: `## Approach`,
   `## Common mistakes`, `## In an interview` (optional).
9. **JSON problems** (`json` category): the data has a `jsonb` column, but the **answer returns
   plain columns** (text, numbers, dates), never jsonb, so grading stays exact Postgres text
   on ordinary types. Keep each JSON value short enough to read in a table cell (a handful of
   keys, small arrays). Say in the statement what to do when a key is missing or JSON `null`,
   and which type to cast to (`->>` gives text; `'10' > '9'` is false as text).

## 3. Test-case checklist

Each problem has **at least 5 tests** (Easy) / **7** (Medium) / **8** (Hard). Pick the ones that
apply; every test file states what it checks (`-- checks:`), which is shown when it fails.

| Kind | What it catches |
|---|---|
| Sample | The visible example; must match the statement exactly |
| NULLs | NULL in join keys, in measured columns, in the GROUP BY column; `NOT IN` + NULL |
| Ties | Equal values at the ranking boundary (top-N, second-highest, "most") |
| Empty / no match | A group with no rows, a customer with no orders, a whole table empty when that's legal |
| Duplicates | Repeated rows, the same event twice, a one-to-many join that fans out |
| Boundaries | First/last day of month, year end, leap day, midnight timestamps, `>=` vs `>` |
| Single row / single group | Off-by-one in LAG/LEAD, windows of size 1 |
| Case & whitespace | Mixed-case or padded strings when the problem involves text |
| Larger dataset | A few thousand generated rows: catches accidental Cartesian joins and wrong grain |
| Order | When `ordered: true`, data inserted in an order that differs from the expected order |
| Ids vs time | Ids are unique but don't promise time order (imports, backfills): where "first" or "latest" is by time, a test has a later row with a lower id. Two events can also share a timestamp |

## 4. Quality gates (enforced by `tools/build-problems.ts`; the build fails on any)

1. Front matter valid; categories and domain in the taxonomy; slug matches folder; ids unique.
2. `schema.sql` and every test load without error.
3. Reference solution runs on every test; result is non-empty on the sample (unless the problem
   is about empty results and sets `sample_may_be_empty: true`).
4. Every `alt/` solution passes every test.
5. **Every trap fails at least one test**, and runs without error on the sample (a trap that
   is only a syntax error proves nothing). (The "are the tests any good" check.)
6. **Determinism**: the reference is re-run with every table's rows stored in reverse order;
   results must match (multiset when unordered, exact sequence when ordered). Catches tie-order
   ambiguity in "top N" and ORDER BY specs.
7. Not all tests produce the same expected output (a suite that can't tell answers apart).
8. Minimum test count for the difficulty (§3).
9. Expected output on every test is under 1,000 rows (keeps the JSON small and diffs readable).
10. **Fast enough for the browser**: the reference and every alt run each test in under 1 s in
    the build. The browser stops a query after 3 s, often on a slower machine, so a correct
    approach near that limit would time out for users. Quadratic self-joins over a big generated
    test are the usual cause: shrink the data, or drop that alt.

Warnings (printed, not fatal): a test that kills no trap and isn't the sample (possibly
redundant); fewer than 3 traps; statement doesn't mention ordering when `ordered: true`.

Also checked: the folder is `NNNN-slug` matching `id` and `slug`; ids and slugs are unique; test
files are `NN-slug.sql` starting at `01`; the domain has a `problems/_domains/<slug>.md`;
`schema.sql` has no INSERTs.

**Workflow**: `npm run build:problems -- --check --matrix` shows, for each trap, which tests
catch it. Aim for every trap to be caught by at least one hidden test, not only the sample (the
pilots are; `tools/build-problems.test.ts` asserts it for them).

**Trap hunting** (chunk 19): put candidate wrong answers in `_hunt/<NNNN-slug>/*.sql` (gitignored;
leading `--` lines say what the mistake is) and run `npm run hunt:traps -- --only NNNN`. It reports
each candidate as `HOLE` (passes every test), `ORDER` (passes only in insertion order), `caught`
or `error`. A real HOLE becomes a new hidden test plus a trap file.

## 5. Study plans

`problems/_plans.yaml` (chunk 12e) lists the study plans in display order: `slug`, `title`, a
one- or two-sentence `blurb`, and `sections` (an optional `title` and an ordered list of problem
slugs). The build fails on an unknown slug, a problem listed twice in one plan, or two plans
with one slug. When a batch lands, add its problems to the plans that fit (the Hard set takes
every Hard problem).

## 6. Launch set target (v1)

About **40 problems**: 14 Easy, 16 Medium, 10 Hard, covering every category at least once and
at least 6 domains. Written in batches (PLAN chunks 10a–10c); each batch reviewed by Yaksh
before it ships. After launch, batches of 10–15.
