## Approach

Keep the June shipments with `WHERE`, on `promised_date`, then make one group per driver. Both
conditions are about the whole group, so both go in `HAVING`: the group must be big enough, and
the number of late shipments in it must be zero.

```sql
HAVING COUNT(*) >= 5
   AND COUNT(*) FILTER (WHERE s.delivered_at IS NULL
                           OR s.delivered_at::date > s.promised_date) = 0
```

`delivered_at::date > promised_date` compares a day with a day, so anything handed over during
the promised date is on time and anything from 00:00 the next day is late. The explicit `IS NULL`
makes a shipment still out count as late; without it, the comparison is NULL and the filter
skips it. Because a perfect driver has no late or missing deliveries, `COUNT(*)` is also their
number of on-time deliveries.

The same test can be written as `SUM(CASE WHEN … THEN 1 ELSE 0 END) = 0`, as
`bool_and(COALESCE(delivered_at < promised_date + 1, false))`, or with `NOT EXISTS` against a
late June shipment for the driver. In every form the NULL needs an explicit decision.

## Common mistakes

- **Dropping late rows in `WHERE`.** `WHERE delivered_at::date <= promised_date` removes the late
  and undelivered shipments before grouping, so every group looks perfect and only the count of
  on-time shipments decides. A late driver with 5 on-time shipments gets the bonus.
- **Letting the NULL slip through.** `CASE WHEN delivered_at::date > promised_date THEN 1 ELSE 0
  END` sends a shipment still out to `ELSE 0`; `bool_and` and `FILTER` skip a NULL in the same
  way. The overdue shipment is never counted as late.
- **Picking the month by delivery time.** Filtering on `delivered_at` drops shipments still out
  altogether. It also moves a shipment promised for 30 June and delivered on 1 July into July,
  where its lateness is no longer seen, and pulls in July shipments delivered early in June.
- **`delivered_at > promised_date`.** The date turns into midnight at the *start* of the
  promised day, so almost every on-time delivery looks late.
- **`>` against the next midnight.** `delivered_at > promised_date + INTERVAL '1 day'` lets a
  hand-over at exactly 00:00 on the next day through. Use `>=`, or compare dates.
- **`COUNT(*) > 5`.** "At least 5" includes a driver with exactly 5.

## In an interview

Say early that "none late" is a condition on a group, so it lives in `HAVING`, and say how you
treat a missing `delivered_at`. Then name the date that puts a shipment in the month: choosing
the promised date keeps the undelivered ones in the report, which is the point of the check.
