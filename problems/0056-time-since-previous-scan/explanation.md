## Approach

Each scan needs one value from another row: the same parcel's scan just before it. That is what
`LAG` does. `PARTITION BY parcel_id` makes the window start again for every parcel, and `ORDER BY
scanned_at, scan_id` puts each parcel's scans in time order, with the smaller id first when two
share a moment:

```sql
scanned_at - LAG(scanned_at) OVER (PARTITION BY parcel_id ORDER BY scanned_at, scan_id)
```

On a parcel's first row `LAG` has nothing to look back at and returns NULL, and a timestamp
minus NULL is NULL, which is the answer the statement asks for. A timestamp minus a timestamp is
an `interval` that Postgres prints in days and `hh:mm:ss`, such as `2 days 04:35:00`.

Without a window function, a correlated subquery can find `MAX(scanned_at)` among the parcel's
earlier scans, or a `LEFT JOIN LATERAL` can take the previous scan with `ORDER BY … DESC LIMIT
1`. Both must break same-moment ties by `scan_id` the same way, for example by comparing the pair
`(scanned_at, scan_id)`.

## Common mistakes

- **No `PARTITION BY`.** The previous row in time is often another parcel's scan, from the same
  busy sorting hub a minute earlier, so the gap is measured from the wrong parcel.
- **Ordering by `scan_id`.** Ids are handed out on upload, not when the scan happens. A scan
  uploaded late is placed after scans that came later, and some gaps even come out negative.
- **`LEAD` instead of `LAG`.** That is the time until the *next* scan: every value sits one row
  off, and the NULL lands on the parcel's last scan instead of its first.
- **Turning the first scan's NULL into zero.** `COALESCE(…, interval '0')` says the parcel was
  scanned straight after an earlier scan that never happened.
- **Seconds instead of an interval.** `EXTRACT(EPOCH FROM …)` gives a number such as `22500`.
  It holds the same information, but the output asks for the interval itself.
- **`AGE()`.** It counts in years, months and days, so a 40-day wait prints as `1 mon 9 days
  01:00:00`. Subtracting the timestamps keeps it in days.

## In an interview

Say what you partition by and what you order by before writing the window, and ask whether the id
column is safe to sort by: ids assigned on insert or upload often don't follow event time. Then
mention ties: if two rows can share an order value, add a tie-breaker so the result is the same
on every run.
