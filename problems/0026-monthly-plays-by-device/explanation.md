## Approach

Two parts: a calendar of the six months, so that every month gets a row, and conditional counts
that turn devices into columns.

`generate_series` builds the months; the cast makes them `date` values rather than timestamps:

```sql
SELECT generate_series(date '2025-01-01', date '2025-06-01', interval '1 month')::date AS month
```

Left-join the plays whose `started_at` falls in `[month, month + 1 month)`, group by the month
only, and count each device with a filter:

```sql
COUNT(p.play_id) FILTER (WHERE p.device = 'tv') AS tv
```

`COUNT` skips NULLs, so a month whose only joined row is the outer join's all-NULL row gets 0 in
every column, including `total`. `COUNT(CASE WHEN p.device = 'tv' THEN 1 END)` and
`SUM(CASE WHEN p.device = 'tv' THEN 1 ELSE 0 END)` with a `COALESCE` are the same idea in older
syntax.

The half-open range on the timestamp (`>=` the first of the month, `<` the first of the next)
catches a play at 23:59:59 on the last day without any date arithmetic. Grouping by
`date_trunc('month', started_at)` works too, as long as the plays are filtered to the half-year by
full dates.

## Common mistakes

- **`GROUP BY month, device`.** The device belongs in the columns, not in the grouping. Grouping
  by it gives several rows per month, each with one device column filled in.
- **`COUNT(CASE … THEN 1 ELSE 0 END)`.** `COUNT` counts values that aren't NULL, and 0 isn't NULL,
  so every device column ends up equal to the month's total. Drop the `ELSE`, or use `SUM`.
- **`SUM(CASE … THEN 1 END)` with no `ELSE`.** In a month with no TV plays, `SUM` has nothing but
  NULLs to add and returns NULL, not 0.
- **Matching on `EXTRACT(MONTH …)` alone.** Month 1 is January of every year, so plays from
  January 2024 are counted in January 2025. Compare full dates.
- **No calendar.** Grouping the plays themselves only produces months that have plays; a quiet
  month is simply missing instead of showing zeros.
- **`COUNT(*)` for the total after the outer join.** The all-NULL row for an empty month is still
  a row, so its total comes out as 1.

## In an interview

Say up front that "monthly" reports need a calendar to drive them: data only tells you about the
months that had activity. And mention that hard-coding the device list is a trade-off: a new
device type would be silently left out of the columns, though `total` would still count it.
