## Approach

Do the aggregation once, at depot level, and keep the raw counts rather than the rates. The
filter keeps March promises that have been delivered, and the on-time test compares a date with a
date:

```sql
COUNT(*) FILTER (WHERE delivered_at::date <= promised_date) AS on_time
```

The network rate then comes from the same counts, summed over all depots in a second CTE that has
exactly one row, so a `CROSS JOIN` puts it next to every depot:

```sql
SELECT 100.0 * SUM(on_time) / SUM(delivered) AS pct FROM per_depot
```

Joining `depots` adds the name. Because the depot counts come from shipments, a depot with nothing
delivered for March never forms a group and drops out. The gap is
`ROUND(100.0 * p.on_time / p.delivered - n.pct, 1)`: subtract the exact rates, round once.
`SUM(on_time) OVER ()` over the per-depot rows is an equally good way to get the network totals.

## Common mistakes

- **Averaging the depot rates.** `AVG(depot_pct)` gives every depot one vote: a depot with 2
  deliveries, both on time, counts as much as one with 8. The network rate is total on-time over
  total delivered.
- **Integer division.** `100 * on_time / delivered` divides `bigint` by `bigint`, so 2 in 3 is
  `66`, not `66.7`. Write `100.0 *` (or cast) before dividing.
- **Counting parcels in transit.** Without `delivered_at IS NOT NULL`, the undelivered shipments
  fall into `COUNT(*)` and, because their comparison is NULL, never into the on-time count: every
  depot with parcels on the road looks worse.
- **Rounding before subtracting.** `ROUND(a, 1) - ROUND(b, 1)` can be 0.1 away from
  `ROUND(a - b, 1)`: 71.43 − 42.86 is 28.57, which rounds to `28.6`, but 71.4 − 42.9 is `28.5`.
- **Comparing the timestamp with the date.** `delivered_at <= promised_date` turns the date into
  midnight at the start of the promised day, so a delivery at 11:25 that day counts as late.
- **Starting from `depots` with a `LEFT JOIN`.** Quiet depots come back with a count of 0 and
  NULL rates; the statement leaves them out.

## In an interview

Say which way you weight the network rate before you write it, and why: the per-shipment rate is
what the business means by "the network", while the average of depot rates answers a different
question ("how punctual is a typical depot?"). Then mention that you keep counts, not rates, until
the last step, which avoids both the weighting bug and the rounding bug.
