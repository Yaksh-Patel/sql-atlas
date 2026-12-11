# Chunk 19: fixes applied by writer B (0057–0107)

Written 2026-12-12, following `apply-brief.md`. Worked in `_w19-b/` (left in place), then copied
65 files into `problems/` one at a time: 26 new tests, 38 new traps and 1 changed alt. No other
existing file was changed. A trap's first `--` line is the candidate's note, made shorter. Some
traps were renamed from their `_hunt/` name; the `_hunt/` name is in brackets.

## Per problem

| Problem | New test(s) | New trap(s) [hunt candidate] | Closes |
|---|---|---|---|
| 0057 | `09-tags-with-punctuation` | `tag-pattern-too-narrow` [tag-letters-dots-only] | E-15 |
| 0060 | `09-mobile-over-the-season-end` | `mobile-must-end-in-season` | E-14 |
| 0061 | `10-near-miss-lines` | `handles-any-non-space` [handles-non-space], `weapon-letters-and-spaces`, `trailing-space-allowed`, `no-start-anchor` | E-1 to E-7. E-2 `killer-non-space` (same mistake as E-1) and E-4 `weapon-may-be-empty`, E-5 `weapon-not-paren` (same family as E-3) are caught by the test, with no trap |
| 0063 | `11-two-values-one-day` | `copies-numbered-per-day` [copies-numbered-per-test], `value-rounded` | E-12, E-13 (closes chunk 18's `value-rounded` seed) |
| 0065 | `11-a-quiet-day` | `days-from-admissions-and-discharges` [days-from-admission-dates], `days-covered-by-stays` [shifts-from-stays-days] | E-10, E-11 |
| 0067 | `09-a-share-ending-in-5` | `share-rounded-as-float` [share-float-half-even] | E-16 |
| 0070 | `07-midnight-edges` | `april-first-midnight-included` [end-inclusive], `march-first-midnight-excluded` [start-strictly-after] | E-8, E-9 (Group 2.2) |
| 0073 | `08-same-day-different-times` | `first-by-day-then-id` | F-7 |
| 0074 | `10-the-same-week-a-year-earlier` | `may-5-to-11-of-any-year` [may-days-any-year], `iso-week-19-of-any-year` [iso-week-any-year] | F-5, F-6 |
| 0077 | `09-first-moment-of-january` | `january-first-midnight-dropped` [start-exclusive] | F-1 |
| 0079 | `10-same-email-different-details` (without rows 3005/3006, see below) | `name-must-match-too` [match-name-too] | F-2. Far-fetched F-60 `tie-by-minute` is caught too, with no trap |
| 0080 | `10-two-bands-worth-the-same` | `sum-distinct-bands` | F-8 |
| 0082 | `12-sign-ups-at-the-same-moment` | `distinct-start-times` | F-9 (rows 1207/1208 kept as proposed) |
| 0084 | `11-joined-after-the-last-session` | `cut-off-includes-joins` [cutoff-includes-joins] | F-10 |
| 0086 | `10-other-visits-on-a-referral` | `any-other-visit-is-a-session` [any-non-assessment-is-session] | G-8 (Group 2.3) |
| 0087 | `09-contractor-with-a-staff-name` | `contractor-matched-by-name` [contractor-name-match] | G-7 |
| 0088 | `08-short-and-odd-answers` | `words-as-skip`, `needs-a-letter-or-digit` [needs-alphanumeric], `string-null-as-skip` [text-null-string] | G-4, G-5, G-6 (chunk 18 seed). Three traps: three different mistakes |
| 0091 | `07-other-years` | `quarter-without-year` [quarter-any-year] | G-1, G-2. G-2 `months-any-year` is caught by the test, with no trap (same mistake) |
| 0092 | `09-ids-out-of-time-order` | `ordered-by-message-id` | G-3 (Group 2.1) |
| 0095 | `08-which-exposure-is-first` | `first-exposure-by-id`, `first-exposure-to-any-experiment` [first-exposure-any-experiment] | G-9 (Group 2.1) and chunk 18's any-experiment seed, which only the generated test caught before |
| 0101 | `08-equal-line-totals` | `sum-distinct-line-totals` [sum-distinct] | H-1 |
| 0103 | `09-half-pennies-at-other-rates` | `monthly-rate-first`, `monthly-rate-rounded` [monthly-rate-six-places] | H-2, H-3, H-4. H-4 `monthly-percent-four-places` is caught by the test, with no trap (same mistake as H-3) |
| 0104 | `09-same-day-different-times` | `lots-by-day-then-id`, `dispatches-by-day-then-id` | H-5, H-6 |
| 0105 | `10-two-touches-same-moment` | `identical-touches-merged` [identical-touches-deduped] | H-7 (Group 2.4) |
| 0105 | none | none; alt `alt/union-unattributed.sql` changed | Group 3: both divisions now use `NULLIF(touch_count, 0)`, and a second leading `--` line says why (the planner may divide before the join drops orders with no touches). Run through the hunt script it now passes every test as loaded and reversed; the old file fails `09-a-year-of-touches` reversed |
| 0107 | `09-back-on-a-cheaper-plan`, `10-comeback-with-a-lower-id` | `largest-charge-of-the-month` [max-charge], `last-by-subscription-id` [last-by-subscription] | the chunk 18 `max-charge` seed (Group 1, replacing chunk 18's test that had an illegal mid-month downgrade), H-8 (Group 2.1) |

## Not applied

- **0079 F-3, F-4** (`email-inner-spaces`, `email-all-whitespace-regex`): Group 2.8 said no (an
  email with a space inside is unrealistic). Rows 3005/3006 were dropped from the proposed
  `10-same-email-different-details`, and the part of its `-- checks:` line about them. Both
  candidates still pass, as expected.
- **0081 F-11** (`needs-account`): Group 2.8 said no (a card purchase with no account). No test.
- **0085 G-10** (`group-by-name`) and far-fetched G-48 (`order-by-text`): Group 2.8 said no (two
  steps with one name). The optional eleven-step test was not added; renaming step 9 to keep it
  for G-48 alone wasn't approved either.
- **0105 `thirty-days-is-not-a-month`** (hunt-H group 5 seed note, "recommend adding it"): not in
  `findings.md`'s approved groups, so not added. `one-month` and `age-interval` are still caught,
  but only by the generated `09-a-year-of-touches`.
- **0103** Common-mistakes line suggested in hunt-H, and the optional explanation lines in
  hunt-E: not applied (`explanation.md` is off limits in this pass).
- Group 4 and the "no" decisions 2.6/2.7 in my range (0072 F-44/F-45, 0087 future `left_on`,
  0083 F-42/F-43): nothing to do, as decided.

## Check results

- `npm run build:problems -- --problems _w19-b --check --matrix`: 51 problems, **0 errors, 0
  warnings**. Each of the 38 new traps fails its problem's new test (several also fail older
  tests). The reference and every alt pass every new test.
- `npm run build:problems -- --check` on the whole `problems/` after copying: 107 problems, 0
  errors, 0 warnings (writer A's state at that moment included).
- Hunt, `--problems _w19-b --only 0057..0107`: **850 candidates, 671 caught, 179 holes (0
  order-only), 0 errors** (before: 222 holes over the same 850, per hunt-E to hunt-H). Every
  candidate named under "Closes" above is now `caught`. The ones not applied (0079 F-3/F-4, 0081
  F-11, 0085 G-10/G-48) still pass, as expected.
- No existing expected output changed: compared the `static`-style JSON built before and after,
  `tests[].expected` by test id, for all 51 problems: 405 existing tests compared, 0 changed, 0
  missing; 26 new tests. Largest new compiled test: 2.4 KB (`0077 09-first-moment-of-january`).
- `_w19-b/` matches `problems/` file for file in my range after the copy.
