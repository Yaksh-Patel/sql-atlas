# Chunk 19: brief for the two writers applying the approved fixes

Written 2026-12-12. Yaksh approved every group in `findings.md` **as recommended**. Writer A owns
0001–0056 (block reports `hunt-A.md` to `hunt-D.md`); writer B owns 0057–0107 (`hunt-E.md` to
`hunt-H.md`).

## What to apply

- **Group 1, every item in your range:** the new test file the block report proposes (its rows
  are already verified), plus the candidate that it catches, copied into the problem's `traps/` as
  a trap. One trap per distinct mistake; when several candidates are the same mistake (e.g. A-1
  and A-2), keep the clearest one or two.
- **Group 2, the "yes" decisions (1–5):** apply those holes the same way: ids that don't follow
  time (0047 D-4, 0092 G-3, 0095 G-9, 0107 H-8), the named boundary (0070 E-8/E-9), named filters
  never exercised (0086 G-8, 0041 C-13/C-14, 0053 D-1), two events at one moment (0105 H-7), a
  click before the start date (0014 A-7 to A-9).
- **Group 2, the "no" decisions (6–8):** do nothing (future `left_on`, dates outside a domain's
  years, unrealistic data). The main session writes the domain-file rules; **don't edit
  `problems/_domains/`.**
- **Group 3 (writer B):** 0105 `alt/union-unattributed.sql`: divide by `NULLIF(touch_count, 0)`
  in both places and add to its leading `--` note why (the planner may compute the division before
  the join drops orders with no touches). Results don't change.
- **Group 4 (writer A):** add 0012 A-15 (`::float` division, then round) as an `alt/` with a
  one-line `--` note. Skip everything else in Group 4 (`23:59:59`, missing `ORDER BY`, 0089's alt).

## House style (read two or three existing problems first)

- Test files: `tests/NN-kebab-name.sql`, the next free number, starting with `-- name:` and
  `-- checks:` lines, then plain `INSERT … VALUES`. **No `generate_series` in a `.sql` test**
  (0027 B-15's proposed test uses it: write the 16 rows out). Every compiled test under 512 KB.
- Trap files: `traps/kebab-name.sql`, starting with one `--` line saying what the mistake is (the
  candidate's note, tightened). Don't reuse an existing trap's name.
- **Don't change** `problem.md`, `explanation.md`, `solution.sql`, `schema.sql` or any existing
  test. No existing test's expected output may change.

## How to work (you share the repo with another writer and a site agent)

1. Make a scratch copy at the repo root: `_w19-a/` (writer A) or `_w19-b/` (writer B), holding
   `problems/_domains`, `problems/_taxonomy.yaml` and your range's problem folders (same depth as
   `problems/`, so generated tests' `../../../tools/lib/rng` import still works). Edit only there.
2. Before editing, build your copy once to a scratch out dir:
   `npm run -s build:problems -- --problems _w19-a --out <scratchpad>/before`.
3. Apply the fixes. Check with `npm run -s build:problems -- --problems _w19-a --check --matrix`:
   0 errors, and each new trap is caught by the new test.
4. Re-check with the hunt: `npm run -s hunt:traps -- --problems _w19-a --only <ids>` (candidates in
   `_hunt/`). Every hole you applied must now be `caught`; the ones not applied may still pass.
5. Build to `<scratchpad>/after` and confirm, with a short script, that every test that existed
   before has the same expected output (compare `static`-style JSON: `problems/<slug>.json` →
   `tests[].expected` by test id).
6. Only when all that is green, copy your changed files (new tests, new traps, the alt) into
   `problems/`, file by file. Don't copy whole folders back.

**Never run git** (not even `git status`), the site build, Vite or Playwright, and don't touch
`src/`, `e2e/`, `tools/` or `.github/`. Leave the scratch folder in place; the main session
deletes it.

## Log: `docs/brainstorming/chunk19/applied-a.md` or `applied-b.md`

Per problem: the test file(s) and trap(s) added, and which finding ids they close. Then anything
you could not apply, and why. Then the check results (build errors/warnings, hunt totals for your
range, "no existing expected output changed").
