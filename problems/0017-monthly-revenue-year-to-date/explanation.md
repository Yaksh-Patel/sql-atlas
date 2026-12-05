## Approach

Three steps:

1. Total delivered revenue per month with `date_trunc('month', ordered_at)` and `GROUP BY`.
2. Build the full list of months with `generate_series` from the first to the last of those
   months, and `LEFT JOIN` the totals onto it, so a quiet month becomes a row with
   `COALESCE(revenue, 0)`. Start the series from the *truncated* months, not from raw
   timestamps.
3. Run two windows over that one-row-per-month list:

```sql
SUM(revenue) OVER (PARTITION BY date_trunc('year', month) ORDER BY month) AS ytd_revenue,
revenue - LAG(revenue) OVER (ORDER BY month) AS change_from_prev_month
```

The `ORDER BY` inside `SUM … OVER` is what makes it a running total: each row adds up the rows
from the start of its partition up to itself. The year partition restarts it each January.
`LAG` has no partition, because January must still see December.

Finally cast the month to `date` (`month::date`); `date_trunc` returns a timestamp, which
prints as `2025-03-01 00:00:00`.

## Common mistakes

- **No `ORDER BY` in the running `SUM`.** Without it the window is the whole partition, so every
  month shows the full year's total.
- **No year partition.** The total keeps running past 31 December and is no longer year to
  date.
- **Partitioning `LAG` by year as well.** Sharing one window is tempting, but then January has
  no previous row and gets NULL instead of its change from December.
- **Skipping the calendar.** Grouping the orders gives no row for a month with no delivered
  orders. The month is missing, and `LAG` in the next month compares with an older month.
- **Stepping from raw timestamps.** `generate_series(MIN(ordered_at), MAX(ordered_at), '1 month')`
  starting on 28 January gives 28 February, 28 March, and then 28 April, which is past a last
  order on 2 April, so April never appears.
- **Taking the range from every order.** A cancelled order in August and a pending one in
  January add months the report shouldn't have.

Grouping by `EXTRACT(MONTH FROM ordered_at)` alone is another classic slip: it merges January
2024 with January 2025.

## In an interview

Say out loud how you handle months with no sales before writing any SQL; it changes both the
row count and every comparison with the previous month. Mention that `SUM(…) OVER (… ORDER BY
…)` uses a `RANGE` frame by default, which only matters when the ordering column has ties; here
there is one row per month, so `ROWS` and `RANGE` give the same answer.
