## Approach

The question "does this parcel still fit?" depends on everything loaded before it, which is a
running total. A window function computes it row by row without grouping the parcels away:

```sql
SUM(weight_kg) OVER (PARTITION BY depot_id ORDER BY queued_at, parcel_id) AS loaded_kg
```

- `PARTITION BY depot_id` gives every depot its own van, starting from 0.
- `ORDER BY queued_at, parcel_id` is the loading order. The `parcel_id` matters: with an
  `ORDER BY` and no frame clause, the default frame is `RANGE BETWEEN UNBOUNDED PRECEDING AND
  CURRENT ROW`, which includes every row that ties with the current one on the sort key. Adding
  `parcel_id` makes every row unique, so each parcel adds only its own weight.

Then keep `loaded_kg <= 150`. That one filter also handles "stop at the first parcel that doesn't
fit": weights are positive, so the running total only grows. The first parcel that goes over
150 kg pushes every total after it over 150 kg too, and lighter parcels behind it are filtered
out with it.

The running total has to be computed before the filter, in a CTE or subquery: a window function
can't appear in `WHERE`, and filtering first would change the totals.

## Common mistakes

- **`< 150`.** The limit is "at or under", so a load of exactly 150.00 kg is allowed.
- **Ordering by `queued_at` alone.** Two parcels queued at the same second are peers under the
  default `RANGE` frame: both get the combined total, so they go on together or stay off
  together, and the `loaded_kg` shown for the first one is wrong. Break the tie with `parcel_id`
  (or write `ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW` and still order by both).
- **Ordering by `parcel_id` or by weight.** The id is a label, not the queue; lightest-first fits
  more parcels but isn't how the bay loads.
- **No `PARTITION BY`.** One running total runs across all depots, so later depots start with
  other depots' parcels on board.
- **`loaded_kg - weight_kg < 150`.** That tests the load *before* the parcel, so the parcel that
  takes the van over the limit goes on too.
- **Skipping and carrying on.** Leaving out a heavy parcel and loading the lighter ones behind it
  is a different (greedy) rule. The statement says the queue stops at the first parcel that
  doesn't fit.

## In an interview

Say out loud that the running total is monotonic because weights are positive; that's what makes
a single `<=` filter equal to "stop at the first overflow". If weights could be negative
(returns taken off the van, say), you'd need to find the first overflowing position per depot
and keep only rows before it.
