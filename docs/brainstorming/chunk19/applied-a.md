# Chunk 19: fixes applied by writer A (0001–0056)

Written 2026-12-12, following `apply-brief.md`. Worked in `_w19-a/` (left in place), then copied
85 new files into `problems/` one at a time: 34 tests, 50 traps and 1 alt. No existing file was
changed. A trap's first `--` line is the candidate's note, made shorter. Some traps were renamed
from their `_hunt/` name; the `_hunt/` name is in brackets.

## Per problem

| Problem | New test(s) | New trap(s) [hunt candidate] | Closes |
|---|---|---|---|
| 0001 | `07-equal-amounts` | `sum-distinct`, `count-distinct-amounts` [count-distinct-amount] | A-1, A-2 |
| 0002 | `10-same-amount-elsewhere` | `top-amount-of-any-category` [revenue-in-any-category] | A-3 |
| 0004 | `07-shared-names` | `count-distinct-names` | A-6 |
| 0009 | `07-same-moment-same-name` | `plays-distinct-start-times` [plays-distinct-start], `group-by-name` | A-10, A-11 |
| 0012 | none | none; alt `alt/float-division.sql` [float-then-round] | A-15 (Group 4) |
| 0013 | `08-no-email-same-moment` | `no-email-keyed-by-time` [null-keyed-by-time] | A-14 |
| 0014 | `07-click-timing` | `clicks-from-start-date` [after-start-date-only], `distinct-click-times` | A-7, A-8, A-9 (Group 2.5). A-8 `first-thirty-days` is caught by the test (row 10006) but not kept as a trap, because it is the same invented date rule as A-7 |
| 0015 | `09-fractional-average`, `10-later-years-and-ties`, `11-repeated-spend` | `average-to-whole-number` [avg-rounded-whole], `average-floored` [avg-floor], `window-then-year-filter`, `average-without-year-end` [inner-open-ended], `tie-by-name` [order-tie-by-name], `average-of-distinct-spends` [avg-distinct] | B-6, B-8 (`inner-upper-inclusive` is caught too, with no trap), B-9, B-18 |
| 0017 | `09-equal-amounts` | `sum-distinct` | B-17 |
| 0019 | `11-nobody-shared` | `zero-share-rate-null` | B-12 |
| 0022 | `10-same-day-different-times` | `day-then-change-id` [day-then-id] | B-11 |
| 0023 | `10-fractions-of-the-average` | `filters-on-rounded-gap` [filter-on-rounded-above-by], `average-to-whole-number` [compare-round-whole-average], `average-floored` [compare-floor-average] | B-5, B-7 |
| 0024 | `11-tied-rises-back-filled` | `tie-by-record-id` | B-3 |
| 0025 | `09-identical-repeat-plays` | `distinct-play-rows` | B-16 |
| 0027 | `11-nothing-on-time`, `12-one-in-sixteen` | `on-time-inner-join`, `on-time-left-join-no-coalesce` [zero-rate-null], `grouped-by-name`, `float-round-times-ten` [float-times-ten] | B-1 (High), B-2, B-14, B-15 |
| 0028 | `12-cancelled-in-the-same-slot` | `joined-back-on-time-only` [min-time-joined-back-min-id], `day-then-id` [order-by-date-then-id] | B-4, B-10 |
| 0029 | `11-orders-at-the-same-second` | `keyed-by-visitor-and-time` [visitor-and-time-partition] | C-5 |
| 0031 | `09-same-second-follow-back` | `who-followed-first` [time-order-dedup] | C-6, C-7. C-7 `different-timestamp-only` is caught by the test; no trap, because it is the same mistake as C-6 |
| 0034 | `11-two-wins-same-start` | `count-distinct-start-times` | C-8 |
| 0035 | `12-exact-half-lift` | `divide-before-multiplying` [divide-first] | C-4 |
| 0038 | `10-peak-after-midnight` | `sweep-per-day` [per-day-sweep], `self-join-same-day` [same-day-self-join] | C-1, C-2 |
| 0039 | `10-eleven-legs`, `11-tenths-of-an-hour` | `leg-cap-seven`, `float-hours` | C-9, C-10 |
| 0041 | `07-zero-latency`, `08-source-on-other-events` | `timed-means-positive`, `coalesce-latency-to-zero` [coalesce-zero-timed], `searches-by-source-key` [filter-by-source-key], `searches-by-source-values` [filter-by-source-values] | C-11, C-12, C-13, C-14 (Group 2.3) |
| 0043 | `09-older-rotation-matches` | `this-year-only` | D-8 |
| 0044 | `11-long-breaks` | `lookback-from-december` | D-7 |
| 0047 | `11-event-ids-out-of-time-order` | `first-by-event-id` | D-4 (Group 2.1) |
| 0051 | `10-midnight-edges` | `july-midnight-in-both-halves` [july-midnight-both], `misses-new-year-midnight` [excl-jan-first] | D-2, D-3 |
| 0052 | `11-trial-after-the-last-payment` | `data-end-from-signups-too` [data-end-with-signups] | D-9 |
| 0053 | `11-bundles-with-no-price-of-their-own`, `12-six-levels-deep` | `unpriced-bundle-counts` [null-price-any-component], `four-levels-only` [depth-cap-4], `five-levels-only` [depth-cap-5] | D-1 (Group 2.3), D-5, D-6 |

## Where I changed the proposed rows

- **0023 test 10:** I left out Nell Castell (`left_on` 2099-12-31). Under Group 2.6 ("no"), a
  `left_on` date is only set once someone has left, so B-13 is not applied. Department 30 still has
  one row (Bashir Rahimi, 1000.00 above an average of 31000.00).
- **0027 test 11:** the Harbourside hand-over is at `23:59:59` instead of `23:59:59.5`, because
  Group 4 skips the `23:59:59` class. B-1, B-2 and B-14 are still caught; the expected rows are as
  proposed.
- **0027 test 12:** the 16 rows are written out as `VALUES`, with no `generate_series`.
- **0019 test 11:** user 93 signs up at `23:59:59`, not `.5` (Group 4). The expected row is as
  proposed.
- **0022 test 10:** loan 372 (the half-second row) is left out (Group 4). Loan 371 still catches
  B-11.
- **0035:** the exact-half test is numbered `12`, not the proposed `13`, because C-3's test 12 is
  not applied.
- **Hunt-B tests** were proposed without `-- name:` and `-- checks:` lines, so I wrote them.

## Not applied, and why

- **0004 A-4/A-5, 0023 B-13** (future `left_on`): Group 2.6 is "no".
- **0006 A-12** (March 2026) is out (Group 2.7). **0006 A-13** is out (Group 4, `23:59:59`). 0006
  gets nothing.
- **0035 C-3** (a delivered order with no lines): Group 2.8 is "no".
- **`23:59:59` / minus-one-second / half-second rows:** 0016, 0019, 0022, 0026 and 0027 (B-19),
  0034 C-15, 0038 C-16, 0051 D-20, 0055 D-21. All are Group 4 skips.
- **Explanation lines** (A-21, B-20, C-45 to C-55, D-18, D-19, C-4's optional line): the brief says
  don't change `explanation.md`, and Group 4 says no `ORDER BY` lines.
- **Domain files:** D-1 and D-4 need a domain line ("a bundle's `list_price` may be NULL too"; ids
  in `site_events` don't follow time). C-13/C-14 may need one too (other event types can carry
  `source`). The brief leaves these to the main session.

## Check results

- `build:problems --problems _w19-a --check --matrix`: **56 problems, 0 errors, 0 warnings.**
  Every one of the 50 new traps fails its new test (each is caught only by the new test). The new
  0012 alt passes every test.
- `hunt:traps --problems _w19-a --only 0001…0056`: **899 candidates, 749 caught, 150 holes, 0
  errors** (before: 695 caught, 204 holes). All 53 applied candidates are now `caught`. The 150
  left are the correct, untestable, far-fetched, Group 2 "no" and Group 4 classes in the block
  reports.
- **No existing expected output changed.** I compared `before/` and `after/` builds,
  `problems/<slug>.json` → `tests[].expected` by test id: 466 existing tests are identical and 34
  are new. The largest new compiled test is about 2 KB, far under 512 KB.
- After copying, `diff -rq` of `_w19-a/<problem>` against `problems/<problem>` is empty for all
  56 folders. `_domains` and `_taxonomy.yaml` are untouched.
