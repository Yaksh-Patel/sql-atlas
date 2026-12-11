# Chunk 19: brief for the trap hunters

Written 2026-12-11 for the Fable 5.2 agents that write candidate wrong answers (PLAN → Chunk 19).
Each agent owns one block of problems and works only inside it.

## Goal

Find wrong answers that the hidden tests accept. For each problem in your block, write **10–15
plausible wrong queries** (up to 20 for Hard ones), run them against the hidden tests with the hunt
script, and report every one that passes. A wrong query that passes means a test is missing.

"Plausible" means a mistake a real learner would make after reading the statement: a misread
rule, a missed edge case (NULLs, ties, duplicates, empty groups, boundaries, the year, time of
day), rounding at the wrong step, the wrong join type, counting the wrong thing, filtering in
WHERE instead of after grouping, an off-by-one window. Not sabotage (`SELECT 1`, hard-coded
answers, deliberately absurd SQL).

## What to read, per problem (`problems/NNNN-slug/`)

- `problem.md` (front matter: `ordered`, `float_tolerance`, `hints`; then the statement). The
  statement is the contract: a query is wrong only if it breaks something the statement says.
- `schema.sql`, `solution.sql`, `alt/*.sql` (other correct answers).
- `traps/*.sql`: the mistakes already caught. Their leading `--` lines say what each one is. Don't
  re-submit these; aim at what they don't cover.
- `tests/`: the hidden datasets (`.sql`, or `.gen.ts` generators). Read them to see which edges
  the data does **not** exercise. That is where holes are.
- Chunk 18 already reviewed every problem. Before writing, grep its notes for your problem ids:
  `docs/brainstorming/chunk18/findings.md` (groups 1–4 are fixed and live; don't re-find them),
  and the matching `review-a.md` (0001–0054) or `review-b.md` (0055–0107), including their
  *Probes that were caught* sections (already tried, already caught). **Group 5 of findings.md**
  lists Lows that still pass: write each one in your block as a candidate (the probe SQL is in
  the review file) so the script re-checks it, then judge it below like any other.

## How to write and run candidates

- One query per file: `_hunt/<NNNN-slug>/<short-kebab-name>.sql` (repo root; `_hunt/` is
  gitignored). Start each file with one or more `--` lines saying what the mistake is.
- A candidate must run on the sample. One that errors proves nothing: fix it or delete it.
- Run your block (comma-separated ids or folder prefixes):
  `npm run -s hunt:traps -- --only 0001,0002,0003` (add `--verbose` to see which tests catch
  each one). Verdicts: **HOLE** passes every test; **ORDER** passes as loaded but fails with the
  rows reversed (still accepted in the browser, so also a hole); `caught`; `error`.
- Iterate: when a whole problem's candidates are caught, try a subtler one or two aimed at edges
  the tests don't have. Stop at 20 per problem.

## Judge every HOLE and ORDER

Give each one exactly one verdict:

- **real**: wrong by the statement as written, and a learner could plausibly write it. Propose
  the smallest fix: a **new** hidden test file (preferred: existing expected outputs don't
  change) with its rows written as the SQL `INSERT`s it would contain, and say what the
  reference returns on it versus the candidate. If the only fix changes an existing test's
  expected output, say so.
- **correct**: actually a right answer by the statement (an equivalent form). Say whether it is
  worth adding as an `alt/`. If it is right only because the statement is ambiguous, say what
  wording would settle it.
- **untestable**: wrong, but no data can catch it (like 0066's missing `ORDER BY`, where Postgres
  happens to sort). Suggest a line for *Common mistakes* in `explanation.md`, or nothing.
- **far-fetched**: technically wrong but nobody would write it. Recommend skipping.

Severity for **real** ones: **High** (a common mistake), **Medium** (a reasonable misreading),
**Low** (unusual but possible).

## Rules

- **Don't edit anything under `problems/`, `src/`, `tools/`, `e2e/` or any committed file**, and
  never run git. You write only `_hunt/<your problems>/` and your report file.
- Don't run `npm run build`, the site build, Vite, or Playwright (other agents share `build/`
  and port 4173). `npm run -s hunt:traps` is the only command you need; `npm run -s
  build:problems -- --check` is allowed but slow and usually unnecessary.
- Keep candidates on the test data as given. Nothing can stop a runaway query here, so avoid
  cross joins that grow with the data.

## Report: `docs/brainstorming/chunk19/hunt-<block>.md`

1. First line: the model ID you are running on.
2. A summary table: problem, candidates, caught, holes, errors (errors should be 0 at the end).
3. Each HOLE/ORDER, most serious first, with an id `<block>-<n>` (e.g. `C-4`): problem,
   candidate file name, the SQL, why it is wrong (quote the statement), verdict, severity, and
   the proposed fix (test rows, or wording, or explanation line).
4. One line per problem where nothing passed ("clean: N candidates, all caught").
5. Group 5 seeds: one line each on what the re-run showed.

Keep the report tight: SQL and test rows in full, prose short.
