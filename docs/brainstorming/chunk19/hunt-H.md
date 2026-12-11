Model: `claude-fable-5-2`

# Chunk 19, hunt H: problems 0097 to 0107

Run: `npm run -s hunt:traps -- --only 0097,0098,0099,0100,0101,0102,0103,0104,0105,0106,0107`
→ `202 candidates in 11 problems: 173 caught, 29 holes (0 order-only), 0 errors`.
Candidates are in `_hunt/<NNNN-slug>/`.

Of the 29 that pass: **8 real** (2 Medium, 6 Low), 7 correct, 11 untestable (wrong only on rows
the domain conventions rule out, or inside a settled class), 3 far-fetched. No High.

Every proposed test below was checked in a scratch copy of the problems (outside the repo) with
`--problems`: the reference and every `alt/` pass it, and it catches the candidates named. All are
**new** test files of a few rows (well under 512 KB); no existing expected output changes.

Two fixes rest on what counts as legal data and need a ruling before they go in: H-7 (two touches
of one visitor at the same second) and H-8 (a later subscription with a lower `subscription_id`).
`problems/_domains/` is silent on both.

One side finding that is not a wrong answer: `0105 alt/union-unattributed.sql` fails with
`division by zero` on test 09 when the rows are loaded in reverse order (see Notes).

## Summary

| Problem | Candidates | Caught | Holes | Errors |
|---|---|---|---|---|
| 0097 season-standing-by-region | 16 | 15 | 1 | 0 |
| 0098 shipments-still-open-end-of-march | 18 | 15 | 3 | 0 |
| 0099 orders-by-value-band | 18 | 13 | 5 | 0 |
| 0100 double-booked-clinicians | 20 | 20 | 0 | 0 |
| 0101 order-totals-at-the-price-in-force | 20 | 14 | 6 | 0 |
| 0102 review-scores-wide-to-long | 17 | 17 | 0 | 0 |
| 0103 loan-repayment-schedule | 20 | 14 | 6 | 0 |
| 0104 fifo-cost-of-each-dispatch | 20 | 18 | 2 | 0 |
| 0105 linear-attribution-across-touches | 19 | 17 | 2 | 0 |
| 0106 accounts-linked-through-shared-devices | 14 | 12 | 2 | 0 |
| 0107 monthly-recurring-revenue-movements | 20 | 18 | 2 | 0 |
| **Total** | **202** | **173** | **29** | **0** |

## Real holes

### H-1. 0101 `sum-distinct` — real, Medium

```sql
SELECT o.order_id, o.ordered_at, SUM(DISTINCT i.quantity * p.price) AS total
FROM orders o
JOIN order_items i ON i.order_id = o.order_id
JOIN price_history p ON p.product_id = i.product_id
 AND o.ordered_at >= p.valid_from AND (p.valid_to IS NULL OR o.ordered_at < p.valid_to)
GROUP BY o.order_id, o.ordered_at;
```

Wrong: "an order's total is the sum of its lines". Two lines of one order that come to the same
amount are added once. No test has such an order, not even the generated one. (Same habit as A-1.)

**Fix**: new `tests/08-equal-line-totals.sql`:

```sql
-- name: Lines with the same total
-- checks: Two lines of one order can come to the same amount (1 x 12.00 and 2 x 6.00, or two products at the same price): each line is added, so the order total counts both.
INSERT INTO price_history VALUES
    (180, 12.00, '2025-01-01 00:00:00', '2025-06-01 00:00:00'),
    (180, 15.00, '2025-06-01 00:00:00', NULL),
    (181,  6.00, '2025-01-01 00:00:00', NULL),
    (182, 12.00, '2025-02-01 00:00:00', NULL);
INSERT INTO orders VALUES
    (7001, 81, '2025-03-10 10:00:00'),
    (7002, 82, '2025-03-11 15:30:00'),
    (7003, 83, '2025-07-02 09:45:00'),
    (7004, 81, '2025-07-03 18:20:00');
INSERT INTO order_items VALUES
    (7001, 180, 1), (7001, 182, 1),
    (7002, 180, 1), (7002, 181, 2), (7002, 182, 3),
    (7003, 180, 2), (7003, 181, 5),
    (7004, 181, 1);
```

Reference: 7001 24.00, 7002 60.00, 7003 60.00, 7004 6.00. The candidate gives 12.00, 48.00, 30.00,
6.00.

### H-2. 0103 `monthly-rate-first` — real, Medium

```sql
-- the reference, with the interest line changed to:
CROSS JOIN LATERAL (SELECT ROUND(s.balance_after * (l.annual_rate / 100 / 12), 2) AS interest) AS m
```

Wrong: "a twelfth of `annual_rate` percent of it, rounded to the nearest penny, halves rounding
up". Working out a monthly rate first is the natural way to write it, but `7.00 / 100 / 12` is
cut off at about 20 digits (0.0058333…), so interest of exactly 7.035 comes out as 7.03499… and
rounds **down**. Every rate in every test (generated one included, by design) is a multiple of
0.03, where the monthly rate is an exact decimal, so the order of the arithmetic never shows.
`problems/_domains/finance.md` puts no such limit on rates.

### H-3, H-4. 0103 `monthly-rate-six-places`, `monthly-percent-four-places` — real, Low

```sql
-- monthly-rate-six-places
CROSS JOIN LATERAL (SELECT ROUND(s.balance_after * ROUND(l.annual_rate / 1200, 6), 2) AS interest) AS m
-- monthly-percent-four-places
CROSS JOIN LATERAL (SELECT ROUND(s.balance_after * ROUND(l.annual_rate / 12, 4) / 100, 2) AS interest) AS m
```

Wrong for the same reason: the monthly rate is rounded before it is used. With rates in steps of
0.03 the monthly rate never has more than 6 decimal places, so both pass. (Rounding the rate to 4
places, `monthly-rate-four-places`, is already caught.)

**Fix for H-2, H-3 and H-4**: new `tests/09-half-pennies-at-other-rates.sql`:

```sql
-- name: Half pennies at rates that don't divide evenly
-- checks: At 7.00%, 10.00% and 1.00% a year the monthly rate is a recurring decimal (0.58333...% a month), and the first month's interest is exactly half a penny over (7.035, 5.005, 4.505): it rounds up, which needs balance x rate worked out before dividing by 1200.
INSERT INTO loans VALUES
    (371, 1206.00,  7.00,  410.00, '2025-02-12'),
    (372,  600.60, 10.00,  205.00, '2024-08-31'),
    (373, 5406.00,  1.00, 1810.00, '2025-10-31');
```

Reference, payment 1: interest 7.04, 5.01, 4.51. All three candidates give 7.03, 5.00, 4.50 and
drift from there. The alt (`principal * annual_rate / 1200`) passes. Worth a Common-mistakes line
in `explanation.md` too: "multiply first, divide last: a monthly rate worked out on its own is a
recurring decimal for most rates".

### H-5, H-6. 0104 `lots-by-day-then-id`, `dispatches-by-day-then-id` — real, Low

```sql
-- the reference, with one window changed:
-- lots-by-day-then-id
WINDOW w AS (PARTITION BY item_code ORDER BY received_at::date, lot_id)
-- dispatches-by-day-then-id
WINDOW w AS (PARTITION BY item_code ORDER BY dispatched_at::date, dispatch_id)
```

Wrong: "by `received_at`, and for lots that arrived at the same moment, lowest `lot_id` first"
(same wording for dispatches). Ordering by the day lets the id decide between two lots (or
dispatches) hours apart on one day. No test, generated one included, has two of the same item on
one day with ids running against the time.

**Fix**: new `tests/09-same-day-different-times.sql`:

```sql
-- name: Same day, different times
-- checks: Two lots arrive on the same day hours apart and the later one has the lower lot_id; two dispatches leave on the same day and the later one has the lower dispatch_id. The order is by the full timestamp; ids only break ties at the same moment.
INSERT INTO stock_lots VALUES
    (386, 'WRAP-500', '2025-10-06 08:00:00', 10, 18.00),
    (381, 'WRAP-500', '2025-10-06 15:00:00', 10, 20.00),
    (388, 'WRAP-500', '2025-10-13 09:00:00', 10, 19.00);
INSERT INTO stock_dispatches VALUES
    (987, 'WRAP-500', 2, '2025-10-07 07:30:00',  6),
    (982, 'WRAP-500', 5, '2025-10-07 16:00:00',  8),
    (989, 'WRAP-500', 4, '2025-10-14 07:30:00', 10);
```

Reference: 987 → 1 lot, 108.00; 982 → 2 lots, 152.00; 989 → 2 lots, 196.00. H-5 charges 987 at
120.00 (lot 381 first); H-6 gives 982 the first 8 units, 144.00.

### H-7. 0105 `identical-touches-deduped` — real, Low (rests on the domain)

```sql
WITH t AS (SELECT DISTINCT visitor_id, channel, touched_at FROM touches),
pairs AS (
    SELECT o.order_id, o.order_total, t.channel, COUNT(*) OVER (PARTITION BY o.order_id) AS touch_count
    FROM orders o LEFT JOIN t ON t.visitor_id = o.visitor_id
     AND t.touched_at <= o.ordered_at AND t.touched_at >= o.ordered_at - INTERVAL '30 days'
)
SELECT channel, ROUND(SUM(1.0 / touch_count), 2) AS credited_orders, ROUND(SUM(order_total / touch_count), 2) AS credited_revenue
FROM pairs GROUP BY channel;
```

Wrong: "Two touches from the same channel are two shares." Two touches of one visitor in one
channel at the same second are collapsed into one. No test has such a pair. **Domain call**:
`marketing.md` doesn't say whether two touches of a visitor can share a `touched_at`; if they
can't, this is untestable and should be skipped.

**Fix** (if legal): new `tests/10-two-touches-same-moment.sql`:

```sql
-- name: Two touches at the same moment
-- checks: Two email touches of one visitor logged at the same second are two touches and two shares: email gets two thirds of the order, search one third.
INSERT INTO touches VALUES
    (900901, 1901, 'email',  '2025-09-20 08:00:00'),
    (900902, 1901, 'email',  '2025-09-20 08:00:00'),
    (900903, 1901, 'search', '2025-09-22 12:00:00');
INSERT INTO orders VALUES
    (80901, 1901, '2025-09-25 10:00:00', 90.00);
```

Reference: email 0.67 / 60.00, search 0.33 / 30.00. The candidate gives 0.50 / 45.00 each.

### H-8. 0107 `last-by-subscription` — real, Low (rests on the domain)

```sql
-- the reference, with viewer_mrr changed to:
viewer_mrr AS (
    SELECT DISTINCT ON (viewer_id, month) viewer_id, month, amount_pence AS mrr
    FROM charges                      -- charges also selects s.subscription_id
    ORDER BY viewer_id, month, subscription_id DESC, paid_at DESC
),
```

Wrong: "the last charge they paid in it, over all their subscriptions". This takes the charge of
the highest `subscription_id` instead. In every test a viewer's later subscription has the higher
id, so the two agree. **Domain call**: `streaming.md` says payment ids are not in time order but
says nothing about subscription ids. If they are meant to follow start order, this is untestable
(ordering by `started_at DESC` instead is then fully equivalent) and the fix is one line in the
domain file, not a test.

**Fix** (if a lower id for a later subscription is legal): new
`tests/10-comeback-with-a-lower-id.sql`:

```sql
-- name: Comeback subscription with a lower id
-- checks: The subscription a viewer comes back on has a lower subscription_id than the one they left (816 then 811), both charged in March: the last charge by time is the MRR.
INSERT INTO subscriptions VALUES
    (816, 85, 'premium', '2025-02-03 09:00:00'),
    (811, 85, 'basic',   '2025-03-25 14:00:00');
INSERT INTO payments VALUES
    (98104, 816, '2025-02-03 09:00:00', 1599),
    (98101, 816, '2025-03-03 09:00:00', 1599),
    (98103, 811, '2025-03-25 14:00:00', 599),
    (98102, 811, '2025-04-25 14:00:00', 599);
```

Reference: February new 1599; March contraction 1000, closing 599; April no movement, closing
599. The candidate keeps March at 1599 and books the contraction in April.

## Correct (equivalent forms that pass)

- **0099 `between-to-24-99`**: `BETWEEN lo AND lo + 24.99` per closed band. Right for
  `numeric(10,2)`. Not worth an alt.
- **0101 `first-period-ending-after`**: ignores `valid_from`, takes the first period ending after
  the order. Right under "Every order line falls inside exactly one period" (chunk 18 note). No alt.
- **0101 `open-end-is-now`**: `COALESCE(valid_to, NOW())`. Right for any order not dated in the
  future. No alt.
- **0103 `order-by-due-date`**: `ORDER BY loan_id, due_on` is the same order as `payment_no`.
- **0103 `float-interest`**: interest worked out in float8, rounded as numeric. Passes the new
  half-penny test as well (float8 holds these products exactly enough). Not provably wrong on any
  legal row; leave.
- **0105 `float-shares`**: shares added in float8, total rounded at the end. Same judgment.
- **0107 `expansion-greater-or-equal`**: `mrr >= prev_mrr` in the expansion filter; an equal MRR
  adds 0.

## Untestable (list only)

- **Settled classes**: 0098 `end-235959` (`<= '2025-03-31 23:59:59'`); 0101
  `between-minus-one-second` (`BETWEEN valid_from AND valid_to - 1 second`, the same class);
  0099 `no-order-by` (scalar-subquery form over a `VALUES` list comes out in the order written).
  Suggested Common-mistakes line for 0099: "Without `ORDER BY` the bands only happen to come out
  in the order you listed them."
- **Ruled out by the domain files**: 0098 `year-2025-or-later` (timestamps are 2023 to 2025, so
  no March 2026); 0099 `negatives-into-lowest-band` (seed), `zero-amount-dropped`,
  `top-band-capped-at-1000` (amounts are 2.50 to 900.00, never negative); 0101 `open-end-is-2026`
  (no order after 2025); 0106 `text-min` (`MIN` over ids as text; every player id has four digits).
- **Inside the tolerance**: 0097 `rounded-nine-places` (chunk 18: harmless).
- **Two readings, tests agree**: 0101 `left-join-orders` (seed; see below).

## Far-fetched (skip)

- 0098 `in-transit-like`: also treats `cancelled` and `returned` as closed. Those statuses don't
  exist in the data or the domain; a test would have to guess the exact words.
- 0103 `capped-at-60-payments`: a recursion guard at 60 payments. A longer loan only moves the bar
  (a cap of 24 is already caught by test 02).
- 0106 `hop-limit-twenty`: a hop cap of 20. Same: a cap of 4 is a trap, a cap of 10 is caught by
  the generated test, and any longer chain only moves the bar.

## Clean problems

- 0100: clean: 20 candidates, all caught.
- 0102: clean: 17 candidates, all caught.

## Group 5 seeds

- **0099 negative amounts** (`negatives-into-lowest-band`): still passes. Untestable under the
  domain (no negative amounts). Chunk 18's wording fix stands: "Every order counts, however large;
  amounts are never negative."
- **0101 order with no lines** (`left-join-orders`): still passes. No test can decide it without
  picking a reading. Chunk 18's wording fix stands: "Every order has at least one line, and every
  line falls inside exactly one period of its product."
- **0105 one month instead of 30 days** (`one-month`): still caught only by `09-a-year-of-touches`.
  Chunk 18's `thirty-days-is-not-a-month` test re-verified in scratch (as `tests/11-…`): it catches
  `one-month`, and also `age-interval` (the gap measured with `age()`), which is likewise caught
  only by test 09 today. Recommend adding it, and keeping `one-month` as a trap.
- **0107 largest charge of the month** (`max-charge`): still caught only by
  `08-two-years-of-subscribers`. Chunk 18's proposed test has a downgrade charged mid-month, which
  `streaming.md` rules out ("A downgrade starts the new subscription on the old one's next renewal
  day"). A legal version (cancel, then come back on a cheaper plan in the same month, as test 07
  already does at equal prices), verified in scratch as `tests/09-back-on-a-cheaper-plan.sql`:

```sql
-- name: Back on a cheaper plan in the same month
-- checks: A viewer charged 1599 on 3 March cancels and comes back on the 599 plan on 25 March: March's MRR is 599 (the last charge, not the largest), so March shows a contraction of 1000 and April shows none.
INSERT INTO subscriptions VALUES
    (800, 81, 'premium', '2025-02-03 09:00:00'),
    (801, 81, 'basic',   '2025-03-25 14:00:00'),
    (802, 82, 'basic',   '2025-03-10 11:00:00');
INSERT INTO payments VALUES
    (98004, 800, '2025-02-03 09:00:00', 1599),
    (98001, 800, '2025-03-03 09:00:00', 1599),
    (98005, 801, '2025-03-25 14:00:00', 599),
    (98002, 801, '2025-04-25 14:00:00', 599),
    (98006, 802, '2025-03-10 11:00:00', 599),
    (98003, 802, '2025-04-10 11:00:00', 599);
```

  Reference: February new 1599, closing 1599; March new 599, contraction 1000, closing 1198; April
  no movement, closing 1198. `max-charge` shows no contraction in March (closing 2198) and books it
  in April. Keep `max-charge` as a trap.

## Notes (not holes)

- **0105 `alt/union-unattributed.sql` is not stable under row order.** Run as a candidate, the hunt
  script marks it ORDER: it passes every test as loaded, but on `09-a-year-of-touches` with the
  rows reversed it fails with `QueryError: division by zero` (seen with a scratch copy of the hunt
  script that prints the error). The same alt with the correlated count replaced by
  `COUNT(*) OVER (PARTITION BY o.order_id)`, or with only its NULL row wrapped in `ROUND(…, 2)`,
  passes both ways, so it looks like a plan-dependent effect in PGlite rather than a logic error. I
  did not find the cause. The build gate only runs alts as loaded, so it is green today; worth a
  look before a learner with the same shape hits it.
- **Caught only by the generated test** (all caught today; one hand-written row each would give a
  readable diff): 0100 `minute-field-of-interval` (`EXTRACT(MINUTE FROM interval)`, which drops the hours of
  an overlap of an hour or more; no hand-written test fails it), `order-by-ids-only`,
  `different-patients-only`; 0098 `no-id-tie-break`, `order-by-day-then-id` (test 06 is meant to
  catch the tie-break and doesn't as loaded); 0101 `grouped-by-time-only`; 0104
  `distinct-prices-as-lots`; 0105 `age-interval`, `shares-rounded-to-four-places`; 0106
  `hop-limit-ten`.
- 0103: one candidate that charged the full annual rate every month never ends (the balance grows
  for ever) and hung the hunt run; it was removed and is not in the counts. The statement's "the
  payment is always more than the first month's interest" is what keeps honest answers finite.
