# Chunk 19: trap hunting, merged findings for Yaksh

Written 2026-12-12. Eight Fable 5.2 hunters (every one confirmed `claude-fable-5-2`) each wrote
10–20 plausible wrong answers per problem for one block, ran them with `npm run hunt:traps`, and
judged every one that passed. Full detail (the SQL, why it is wrong, the proposed test rows) is in
`hunt-A.md` … `hunt-H.md`; ids below (A-1, G-3, …) point there.

**Headline:** 1,749 wrong answers tried, 1,323 caught. Of the 426 that passed, **111 are real
holes** (1 High, about 25 Medium, the rest Low). The others are correct answers in another form
(~100), can't be caught by any legal data, including the two settled classes in Group 4 (~150), or are far-fetched (~50). None of the 426 is a
correct answer that gets rejected. Every proposed fix is a **new** test file of plain `INSERT …
VALUES` rows. No existing expected output changes, and nothing the learner sees changes. Each fix
was checked in a scratch copy: the reference and every alt pass it, and it catches the named
candidates.

| Block | Problems | Tried | Caught | Passed | Real (H / M / L) |
|---|---|---|---|---|---|
| A | 0001–0014 | 202 | 158 | 44 | 14 (0 / 2 / 12) |
| B | 0015–0028 | 245 | 197 | 48 | 27 (1 / 4 / 22) |
| C | 0029–0042 | 209 | 134 | 75 | 16 (0 / 3 / 13) |
| D | 0043–0056 | 243 | 206 | 37 | 9 (0 / 2 / 7) |
| E | 0057–0070 | 243 | 164 | 79 | 16 (0 / 5 / 11) |
| F | 0071–0084 | 218 | 153 | 65 | 11 (0 / 3 / 8) |
| G | 0085–0096 | 187 | 138 | 49 | 10 (0 / 3 / 7) |
| H | 0097–0107 | 202 | 173 | 29 | 8 (0 / 2 / 6) |
| **Total** | | **1,749** | **1,323** | **426** | **111** |

## Group 1: new hidden tests and traps, no question attached. Recommended: approve as a group

The High one first:

- **0027** (B-1, B-2, B-14): a depot with **no on-time shipments** disappears (inner join), or
  shows NULL instead of 0.0. No test has such a depot. One new test also has two depots sharing a
  name.

Medium:

- **0001** (A-1, A-2) `SUM(DISTINCT amount)`: no two delivered orders on one method share an amount.
- **0002** (A-3) a third-place revenue equal to another category's top amount slips in.
- **0023** (B-5, B-7) comparing on the rounded gap (`ROUND(salary - avg, 2) > 0`). Note: in the new
  test the reference itself returns two people with `above_by` 0.00 (they are 0.0033 above the
  average). That follows from the statement ("above" means above the exact average), but it may
  look odd.
- **0024** (B-3) an exact tie broken by lower `record_id` instead of the earlier date.
- **0028** (B-4) a cancelled appointment in the rebooking's slot wins.
- **0038** (C-1, C-2) plays still running after midnight are forgotten (sweep or self-join per day).
- **0051** (D-2, D-3) a purchase at 00:00 on 1 July counts in both halves (also closes chunk 18's
  0051 seed).
- **0061** (E-1 to E-7) loose patterns for handles, killer and weapon: a chat line like
  "Moss: eliminated Kito" reads as a kill. One test of near-miss lines closes all seven.
- **0065** (E-10, E-11) period days taken from the stays: no test has a day with no admission or
  discharge.
- **0074** (F-5, F-6) 5–11 May (or ISO week 19) of **any year**.
- **0077** (F-1) `used_at > '2025-01-01'` drops a use at 00:00:00.
- **0079** (F-2) matching on the name as well as the email ("names play no part" is never tested).
- **0091** (G-1, G-2) Q3 / July–September of **any year**: the chunk 18 "any year" class, missed there.
- **0101** (H-1) `SUM(DISTINCT quantity * price)`.
- **0103** (H-2 to H-4) monthly rate computed first (`annual_rate / 100 / 12`) rounds an exact
  half-penny down. Every test rate is a multiple of 0.03, so it never shows.

Low (one line each; details in the block reports):

- 0004 A-6 two current staff share a name; 0009 A-10/A-11 two plays start in the same second;
  0013 A-14 two no-email records at the same moment.
- 0015 B-6/B-8/B-9/B-18 average rounded or floored, a window reaching into 2026, a name tie-break,
  `AVG(DISTINCT)`; 0017 B-17 `SUM(DISTINCT)`; 0019 B-12 a writer with 0 sharers; 0022 B-11 latest
  change by calendar day; 0025 B-16 identical repeat plays; 0027 B-15 rounding a double half-to-even;
  0028 B-10 order by date then id.
- 0029 C-5, 0031 C-6/C-7, 0034 C-8: two rows in the same second; 0035 C-4 divide before
  multiplying; 0039 C-9/C-10 a leg cap of 6–10, float hours breaking a tie; 0041 C-11/C-12 a 0 ms
  latency treated as untimed.
- 0043 D-8 only 2025 matches; 0044 D-7 sessions before December dropped before `LAG`; 0052 D-9
  the last month taken from sign-ups too; 0053 D-5/D-6 a walk capped at 4–5 levels.
- 0057 E-15 tags with a dot or hyphen; 0060 E-14 a mobile session that must end in its season;
  0063 E-12/E-13 copies numbered per day, values rounded; 0067 E-16 rounding a double.
- 0073 F-7 first order by day then id; 0080 F-8 `SUM(DISTINCT)` over bands; 0082 F-9
  `COUNT(DISTINCT started_at)`; 0084 F-10 the cut-off taken from `joined_at` too.
- 0087 G-7 a contractor with a staff member's name; 0088 G-4 to G-6 "none", "n/a", "-" or the
  string `"null"` as a skip (chunk 18 seed).
- 0104 H-5/H-6 lots and dispatches ordered by day then id.
- 0107: a domain-legal replacement for chunk 18's proposed `max-charge` test (H, group 5
  seeds), so the mistake is caught by a hand-written test, not only the generated one.

## Group 2: holes that depend on what counts as legal data. One decision each

Each answer settles several holes. A "yes" adds the test; a "no" makes them untestable, and I'd
write the rule into the domain file so later problems follow it.

1. **Ids that don't follow time** (0047 D-4, 0092 G-3 Medium, 0095 G-9 with chunk 18's seed, 0107
   H-8). Can an id be lower than an earlier row's (imports, backfills)? **Recommended: yes.**
   "Order by time, not by id" is a lesson worth testing.
2. **The exact boundary the statement names** (0070 E-8 Medium, E-9: an appointment at exactly
   00:00 on 1 April). The statement already says "up to, but not including, 00:00 on 1 April".
   **Recommended: yes.**
3. **A filter the statement names, never exercised**: 0086 G-8 (another visit type on a referral),
   0041 C-13/C-14 (another event type with a `source`), 0053 D-1 Medium (a bundle with a blank
   `list_price`: the statement says a bundle's own price "plays no part"). **Recommended: yes.**
4. **Two events at the same moment** (0105 H-7, two touches in the same second). **Recommended: yes**
   (the same thing is already accepted elsewhere in Group 1).
5. **A click before the campaign's start date** (0014 A-7 to A-9). **Recommended: yes** (tracking
   links go live before launch).
6. **A leaving date in the future** (0004 A-4/A-5, 0023 B-13, 0072 F-44/F-45, 0087). The statements
   define "current" as `left_on` is NULL, so the reference counts someone with a future date as
   gone, which reads oddly, and the candidates rely on `CURRENT_DATE`. **Recommended: no**; say in
   the HR domain file that `left_on` is only set once someone has left.
7. **Dates outside a domain's years** (0006 A-12 a March 2026 row in finance; 0083 F-42/F-43 an
   order on 1 January 2026). **Recommended: no**; the "any year" mistakes are caught with earlier
   years.
8. **Data that is unrealistic**: 0035 C-3 (a delivered order with no lines; chunk 18 also said no),
   0079 F-3/F-4 (an email with a space inside), 0081 F-11 (a card purchase with no account;
   `finance.md` gives NULL accounts only to unmatched payments), 0085 G-10 (two steps with one
   name). **Recommended: no.**

## Group 3: one fix outside the tests

- **0105 `alt/union-unattributed.sql` is fragile.** It passes as the rows are loaded but fails test
  09 with *division by zero* when they are reversed. I found the cause: the planner aggregates
  orders early, before the join drops the orders with no touches, so `1.0 / touch_count` runs on a
  count of 0. Postgres doesn't promise the order things are evaluated in, so this isn't an engine
  bug. **Recommended:** change it to `NULLIF(touch_count, 0)` (same results) and note why in its
  comment.

## Group 4: settled or your call, no data fix

- **`<= '… 23:59:59'`** still passes in about 20 problems (all test times are whole seconds).
  Chunk 18 decided to skip this. **Recommended: skip again.**
- **A missing or partial final `ORDER BY`** passes in about 25 problems because Postgres happens to
  return the rows sorted (they stay sorted with the rows reversed too). No data can catch it. Options:
  a *Common mistakes* line in each explanation (the 0066 precedent), or nothing. **Recommended:
  nothing.** The grader does check order wherever the data can show it, and 25 near-identical
  lines would be clutter.
- **Possible alts** (correct forms learners write): 0012 A-15 (`::float` division, then round) and
  0089 G-18. **Recommended:** add 0012's; skip 0089's.

## No action

- ~100 **correct** (float vs numeric within tolerance, equivalent shapes, rounding that can't
  change the result), ~150 **untestable** (data the domain rules out, values compared as text) and
  ~50 **far-fetched**: listed in each block report.
- **Chunk 18 group 5 seeds**, all re-run: 0006/0016/0019/0022/0026/0051 `23:59:59` still pass
  (Group 4); 0013's blank email is now correct (the statement says emails are never blank); 0047,
  0072, 0089 and 0040 are correct; 0057, 0061, 0064, 0067 and 0099 are untestable under the
  domain files; 0051, 0063, 0079, 0081, 0088, 0095 and 0107 are in Groups 1–2 above; 0101's
  wording fix stands.
- About 30 mistakes are caught only by a generated test. That's fine while those tests stay.

## The hunt script, for later

`npm run hunt:traps` can't stop a runaway query (PGlite runs in-process): one 0103 candidate whose
balance grew without end hung a run and was dropped. If hunting becomes routine, run each problem
in a worker with a timeout.
