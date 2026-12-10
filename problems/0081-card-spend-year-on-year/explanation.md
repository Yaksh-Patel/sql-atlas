## Approach

Two steps: one total per calendar month, then each 2025 month beside the month a year earlier.

1. Group the card purchases by `date_trunc('month', posted_at)::date`. The cast matters for the
   output (`date_trunc` on a timestamp returns a timestamp, which prints with `00:00:00`), and it
   makes the arithmetic in the next step plain date arithmetic.
2. Join the monthly totals to themselves on the calendar, not on row positions:

```sql
FROM monthly cur
LEFT JOIN monthly prev ON prev.month = (cur.month - interval '1 year')::date
```

   The `LEFT` keeps a 2025 month whose 2024 month has no row. For that month `prev.spend` is
   NULL, so `COALESCE(prev.spend, 0)` prints the 0 the statement asks for, and the growth,
   `ROUND(100 * (cur.spend - prev.spend) / prev.spend, 1)`, comes out NULL on its own. If you
   coalesce first and divide by the 0, Postgres raises *division by zero*; `NULLIF(x, 0)` in the
   denominator is the usual guard.
3. Keep `cur.month` in 2025 and order by it.

`LAG` works too, but only once the gaps are gone: build every month of 2024 and 2025 with
`generate_series`, left join the totals and fill the holes with 0, and then
`LAG(spend, 12) OVER (ORDER BY month)` really is the same month last year. Filter to 2025 months
with spend afterwards, since the window has to see 2024 first. A third style puts the two years
side by side, `SUM(amount) FILTER (WHERE posted_at >= '2025-01-01')` and the same for 2024,
grouped by month number.

## Common mistakes

- **`LAG(spend, 12)` over the months that have purchases.** It counts rows, not months. One
  quiet month anywhere in the last year and the twelfth row back is the wrong month, or there are
  fewer than twelve rows and every comparison is lost.
- **`LAG(spend)` partitioned by month number.** "The previous March" is the previous row in the
  March partition, which is March 2023 when March 2024 had no purchases. The year before means
  exactly one year before.
- **An inner join to last year.** Months that are new this year (nothing a year earlier) drop
  out of the report, and they are often the ones the card team most wants to see.
- **NULL instead of 0.** Without the `COALESCE`, `spend_year_before` shows NULL for a month that
  simply had no spend. Keep the NULL for the growth, which really is undefined.
- **Dividing by this year's spend.** Growth is measured against the base you're growing from:
  200 → 250 is 25 % up, not 20 %.
- **`BETWEEN '2024-01-01' AND '2024-12-31'`** for a year stops at midnight at the start of
  31 December. Use `>= '2024-01-01' AND < '2025-01-01'`.

## In an interview

Say early that a year-on-year comparison is a join on the calendar, and ask whether a month with
no activity should show up as 0 or be missing; both answers change the query. If you prefer
`LAG`, mention the calendar you need underneath it, or the interviewer will ask what happens when
a month is empty. Growth from a zero base is undefined, so NULL (or "new") is the honest output,
not 100 % or an error.
