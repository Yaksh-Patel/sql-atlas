# Chunk 18: fixes applied to 0055–0107 (writer B)

Written 2026-12-11. Applies groups 1–4 of `findings.md` for this range, as approved. Group 5
(review-b findings 14–24, 26–29) is not applied. Finding numbers are `review-b.md`'s.

Verified in a scratch copy (`_w18-fb/`, now deleted) with `--check --matrix`, then copied into
`problems/`. Expected outputs were compared test by test against a build of the untouched
problems: only the three approved changes below differ. Final full run:
`107 problems built, 0 errors, 0 warnings in 26.8 s (check only, nothing written)`.

Expected output that changed (all approved):
- 0062 test 09: two rows added at the end (`213 Hedgerow Foragers 164 90.9`, then
  `214 Dry Stone Wallers 11 90.9`); the five existing rows are unchanged.
- 0086 test 04: a new June 2025 row `2025-06-01, 2, 1, 0, 0.0`; the existing rows are unchanged.
- 0086 test 08: October 2025 goes from `4, 3, 2, 50.0` to `5, 4, 2, 40.0`.

Every other existing test's expected output is unchanged. Largest compiled test touched: 0062
test 09, 223 KB.

## Group 1: year never tested (finding 1)

| Problem | Files | Trap → tests it fails |
|---|---|---|
| 0055 | changed `tests/03-period-edges.sql` (2 October 2024 posts for member 4203, who stays `light`; checks line adds "nor do posts from October 2024"); added `traps/october-of-any-year.sql` | `october-of-any-year fails 03-period-edges` |
| 0059 | changed `tests/04-month-edges.sql` (a late June 2024 shipment for driver 132; checks line extended); added `traps/june-of-any-year.sql` | `june-of-any-year fails 04-month-edges` |
| 0060 | changed `tests/04-other-seasons.sql` (a mobile session in August 2024 for player 3301; checks line extended); added `traps/season-months-of-any-year.sql` | `season-months-of-any-year fails 04-other-seasons` |
| 0062 | changed `tests/08-quarter-edges.sql` (a slow August 2024 report for community 207; checks line extended); added `traps/quarter-of-any-year.sql` | `quarter-of-any-year fails 08-quarter-edges` |
| 0067 | changed `tests/03-month-edges.sql` (an October 2024 fuel purchase; checks line extended); added `traps/october-of-any-year.sql` | `october-of-any-year fails 03-month-edges` |
| 0070 | changed `tests/02-month-edges.sql` (completed visits in March 2024 and March 2026; checks line extended); added `traps/march-of-any-year.sql` | `march-of-any-year fails 02-month-edges` |
| 0077 | changed `tests/06-window-edges.sql` (three January 2024 `backlinks` users; checks line extended); added `traps/months-of-any-year.sql` | `months-of-any-year fails 06-window-edges` |

## Group 1: other filters and rounding

| Problem (finding) | Files | Trap → tests it fails |
|---|---|---|
| 0062 (2, 3) | changed `tests/09-larger-dataset.gen.ts`: three fixed communities added after the seeded loop, so the seeded data is unchanged (213: 149 of 164 = 90.85%; 214: 10 of 11 = 90.91%; 215: 188 of 209 = 89.95%). Checks text and header comment updated. Added `traps/ninety-percent-on-the-rounded-share.sql`, `traps/ordered-by-the-exact-share.sql` | `ninety-percent-on-the-rounded-share fails 09-larger-dataset`; `ordered-by-the-exact-share fails 09-larger-dataset` |
| 0067 (11) | added `tests/08-shares-that-round-alike.sql`, `traps/ordered-by-rounded-share.sql` | `ordered-by-rounded-share fails 08-shares-that-round-alike` |
| 0098 (4) | added `tests/08-statuses-not-in-the-sample.sql` (`customs_hold`, `awaiting_collection`), `traps/sample-open-statuses-only.sql` | `sample-open-statuses-only fails 08-statuses-not-in-the-sample` |
| 0058 (7) | changed `tests/03-null-in-suppression-list.sql` (customer 5207, suppressed on 2 July 2026; checks line extended); added `traps/suppressed-before-the-list-only.sql` | `suppressed-before-the-list-only fails 03-null-in-suppression-list` |
| 0100 (8) | added `tests/09-across-midnight.sql`, `traps/same-day-pairs-only.sql` | `same-day-pairs-only fails 09-across-midnight` |
| 0084 (9) | added `tests/10-last-session-ends-after-midnight.sql` (the latest session starts 23:40 on 30 August and ends 00:25 on 31 August; expected `2025-07-01, 1, 100.0, NULL, NULL, NULL`), `traps/cut-off-from-ended-at.sql` | `cut-off-from-ended-at fails 10-last-session-ends-after-midnight` |
| 0082 (10) | added `tests/11-plans-with-the-same-screen-limit.sql` (`standard` and `duo` both have 2 screens, and `standard` is inserted first; expected order basic, duo, standard, premium), `traps/tie-broken-the-wrong-way.sql` | `tie-broken-the-wrong-way fails 11-plans-with-the-same-screen-limit` |

## Group 2: 0086 (findings 5, 6)

- Changed `tests/04-last-day-of-each-window.sql`: referral 43006 assessed at 00:00:00 on day 15
  (not in time), and referral 43007 assessed in time whose only session is at 00:00:00 on day 29
  (not started). The checks line now ends "…day 15 and day 29 don't (not even at 00:00:00) …:
  catches windows that stop at midnight or run into the next day."
- Changed `tests/08-same-day-steps.sql`: referral 47005, whose only session has the same
  timestamp as its assessment. The checks line adds "and nor does a session at the very same
  moment as the assessment."
- Added traps:
  - `session-at-the-same-moment fails 08-same-day-steps`
  - `day-15-at-midnight-in-time fails 04-last-day-of-each-window`
  - `day-29-at-midnight-in-time fails 04-last-day-of-each-window` (the 28-day slip from finding
    6: the same test 04 rows catch it)

## Group 3: statement wording

- **0059** `problem.md`. Old: "…from 1 to 30 June 2025, whenever it was delivered, or if it
  hasn't been delivered yet." New: "…from 1 to 30 June 2025, whenever it was delivered and even
  if it hasn't been delivered yet." Also changed `tests/04-month-edges.sql` (see above). Probe
  kept as `traps/undelivered-in-any-month.sql`:
  `undelivered-in-any-month fails 02-still-out, 08-three-months-of-drivers`.
- **0081** `problem.md`. Old: "A month's **spend** is the total `amount` of its card purchases.
  The data covers…" New: "A month's **spend** is the total `amount` of its card purchases. Every
  amount is more than 0. The data covers…" No test, reference or trap change.

## Group 4: explanations

- **0066** `explanation.md`: added under Common mistakes, after the `STRING_AGG` ordering
  bullet: "**No final `ORDER BY`.** Here the rows happen to come back in `title_id` order anyway,
  because Postgres sorts the rows by the grouping columns to build each ordered `STRING_AGG`.
  That is a side effect of the plan, not a promise: nothing guarantees it, and a different plan
  or engine returns the rows in another order. Keep the `ORDER BY title_id`." No trap (none can
  fail).
- **0071** `explanation.md`: "from 205 to 209 is a step of 4, but only three numbers (206, 207,
  208) are missing" → "from 45 to 49 is a step of 4, but only three numbers (46, 47, 48) are
  missing" (the statement's 41, 42, 44, 45, 45, 49 example).
- **0080** `explanation.md`, three numbers moved to the statement's example (4% on 20–59, 10%
  from 60, an 80-unit line at 2.50):
  - flat rate: "a 120-unit line would get 15% off all 120 units" → "the 80-unit line in the
    example would get 10% off all 80 units, a discount of 20.00 instead of 9.25"
  - one unit short: "A line of exactly 10 units then gets no discount on its tenth unit" → "The
    80-unit line in the example then gets 39 units at 4% and 20 at 10%, one short in each band."
  - integer division: "40 units at 3% becomes 1 unit's worth instead of 1.2" → "the example's
    40 units at 4% become 1 unit's worth instead of 1.6"

## Where this differs from the review, and why

- **0062**: the rounding rows go into the generator of test 09, as instructed, not into a
  `generate_series` test 10. The community ids are 213–215, following on from the generator's
  201–212, instead of 301–303. Post and reporter ids are fixed, with no RNG calls, so the seeded
  data is unchanged.
- **0067 test 08**: the travel purchase has `account_id` 5073, not NULL. The NULL row would
  close finding 15 (requiring an `account_id`), which is in skipped group 5. The checks line drops
  the "no account still counts" sentence.
- **0070**: the year rows went into the existing `tests/02-month-edges.sql`, not a new test 07.
  The review offered this option. It keeps 6 tests, and test 02's expected output is unchanged.
- **0082**: the review proposed adding `('duo', 2)` to test 04, which would change test 04's
  expected output. 0082 is in group 1 ("existing expected output must not change"), so the tie is
  a new test 11 with its own data instead.
- **0086 test 04**: the new rows use ids from the test's own sequence (referrals 43006/43007,
  patients 1306/1307, appointments 5311–5313), not 49001/5901. The dates are as proposed. Each
  slip (day 15, day 29) has its own trap, so the matrix shows that each one is caught.
- **0059, 0067, 0058, 0055, 0060, 0062, 0077**: rows go into the test's existing `VALUES` list,
  not into a second `INSERT`, and each `-- checks:` line now names the new case.
- Trap names are descriptive and have no `zz-` prefix, and their SQL follows the reference's
  layout. The reviewer's other probes in `_w18-b` (`zz-order-by-name`, the float alts and the
  rest) were not copied, because they are not part of an approved fix.

## Open points

- 0080 `traps/integer-percent-of-units.sql` still says "40 units at 3% become 1 unit's worth,
  not 1.2" in its first-line comment. It is still correct, and the brief limited the 0080 change
  to `explanation.md`, so it is left as is.
