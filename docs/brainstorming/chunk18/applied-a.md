# Chunk 18, applied fixes: problems 0001 to 0054

Written 2026-12-11. Applies groups 1 to 4 of `findings.md` for the A range, as approved
("as recommended"; group 5 skipped). Detail of each finding is in `review-a.md`. New tests and
traps were copied from `_w18-a/` where they existed, read first, then renamed to house style
(no `zz-` prefix, a first-line comment saying what the mistake does) and reformatted to match the
folder's reference and other traps. No existing test, reference or alt was changed, so no
existing expected output changed.

Verified with `npm run build:problems -- --problems _w18-fa --check --matrix` on a scratch copy
of the 13 folders (deleted afterwards), then the full `npm run build:problems -- --check`:
`107 problems built, 0 errors, 0 warnings`. Every new trap fails a hidden test, not only the
sample (lines below are from `--matrix`).

## Group 1: new hidden tests and traps (nothing the learner sees changes)

### 0015 Above-average spend campaigns (A-M6)
- Added `tests/08-just-above-average.sql` (as in the review).
- Added `traps/rounded-average.sql`.
- `rounded-average fails 08-just-above-average`

### 0016 Daily active users by platform (A-M5)
- Added `tests/08-other-years.sql` (as in the review).
- Added `traps/month-and-day-without-year.sql`.
- `month-and-day-without-year fails 08-other-years`

### 0019 Note-sharing funnel (A-H1, A-H2)
- Added `tests/10-same-moment-and-other-years.sql` (as in the review).
- Added `traps/month-without-year.sql` (named like 0006's trap for the same mistake) and
  `traps/share-at-same-moment.sql`.
- `month-without-year fails 10-same-moment-and-other-years`
- `share-at-same-moment fails 10-same-moment-and-other-years`

### 0023 Paid above department average (A-M2)
- Added `tests/09-half-penny-averages.sql` (as in the review).
- Added `traps/compares-rounded-average.sql` and `traps/above-by-from-rounded-average.sql`.
- `compares-rounded-average fails 09-half-penny-averages`
- `above-by-from-rounded-average fails 09-half-penny-averages`

### 0024 Largest pay rise (A-M3)
- Added `tests/10-near-ties.sql` (as in the review).
- Added `traps/ranks-rounded-percentage.sql`.
- `ranks-rounded-percentage fails 10-near-ties`

### 0027 Depot on-time vs network (A-H3)
- Added `tests/10-march-of-other-years.sql` (as in the review).
- Added `traps/month-without-year.sql`.
- `month-without-year fails 10-march-of-other-years`

### 0028 Rebooked after a no-show (A-M1)
- Added `tests/11-same-moment.sql` (as in the review).
- Added `traps/same-moment-other-appointment.sql`.
- `same-moment-other-appointment fails 11-same-moment`

### 0044 Back after two weeks (A-H4)
- Added `tests/10-new-years-day.sql` (as in the review).
- Added `traps/includes-new-years-day-2025.sql`.
- `includes-new-years-day-2025 fails 10-new-years-day`

## Group 3: statement wording

### 0022 Loan status at year end (A-M4)
- `problem.md`, output table, `status_since`:
  - Old: "the `changed_at` of the change that set that status (a timestamp)"
  - New: "the `changed_at` of that latest change (a timestamp), even when the change before it
    recorded the same status"
- Added `tests/09-status-recorded-again.sql` (as in the review).
- Added `traps/since-start-of-run.sql` (the review's reading-2 query, kept as a trap).
- Reference unchanged. Hints and explanation don't mention `status_since`.
- `since-start-of-run fails 08-larger-dataset, 09-status-recorded-again`

### 0021 Seven-day average of debits (A-L1)
- `problem.md`:
  - Old: "Money leaving the bank is every transaction whose `direction` is `debit`, across all
    accounts; credits don't count."
  - New: "Money leaving the bank is every transaction whose `direction` is `debit`, across all
    accounts, including debits with no `account_id`; credits don't count."
- Added `tests/09-unmatched-debits.sql` (as in the review).
- Added `traps/drops-unmatched-debits.sql`.
- `drops-unmatched-debits fails 09-unmatched-debits`

### 0035 Products bought together (A-L3)
- The reference sorts by the output column `lift`, which is the rounded value (both alts do the
  same), so the wording names the rounded lift.
- `problem.md`, order line:
  - Old: "then by `lift`, highest first"
  - New: "then by `lift` as shown (rounded), highest first"
- The two readings can be told apart, so I added a test and trap (the review proposed wording
  only):
  - `tests/11-ties-on-rounded-lift.sql`: 33 delivered orders. Pair (300, 301) has 8 × 8 orders
    and pair (310, 311) has 7 × 9, each with one order together, so their lifts are 0.5156 and
    0.5238, both shown as 0.52. Product 399 appears alone in 3 orders so that N is 33 and both
    lifts round the same way. On the rounded lift the pairs tie, so (300, 301) comes first; on
    the exact lift (310, 311) would come first.
  - `traps/sorts-by-exact-lift.sql`: the reference with the exact lift in the sort.
  - `sorts-by-exact-lift fails 11-ties-on-rounded-lift`
- The explanation already says the sort key cuts the same place "even when pairs tie on both
  counts and lift"; it is consistent, unchanged.

### 0013 Unique patients per clinic (A-L5)
- `problem.md`:
  - Old: "A record with no email (`email` is NULL) can't be matched to anything, so it is a
    patient of its own."
  - New: "A record with no email (`email` is NULL; it is never empty or only spaces) can't be
    matched to anything, so it is a patient of its own."
- No test or trap: the note promises the data has no blank emails, and no test or the generator
  (`07-larger-dataset.gen.ts`) has one.
- **What the reference does with a blank email:** `lower(trim(''))` is `''`, not NULL, so the
  reference treats an empty or all-space email as an ordinary email: every blank-email record at
  a clinic becomes one patient. That is odd for the scenario (two unrelated people with a blank
  form would merge), which is why the note rules such data out rather than describing that rule.
  Reference not changed.
- Note: the review proposed "it is never an empty string"; I added "or only spaces", since an
  all-space email trims to an empty one and would also merge.

## Group 4

### 0003 Longest activity streak (A-L2)
- Deleted `alt/self-join-ends.sql`.
- `explanation.md` doesn't describe the self-join approach, so no text change. Nothing else in
  the repo (outside the chunk 17 and 18 notes and `STATUS.md`) names the file.
- 0003 now has 1 alt (`lag-flags.sql`).

## Differences from the review

- Trap names and first-line comments rewritten to house style (listed above); trap bodies are the
  review's probes, laid out like the folder's other traps.
- 0035: a test and trap added (the review proposed wording only), because the two readings can be
  told apart.
- 0013: the data note also covers all-space emails.
- 0021: wording kept closer to the existing sentence ("across all accounts, including debits with
  no `account_id`") than the review's "on any account or on none (`account_id` can be NULL)".
