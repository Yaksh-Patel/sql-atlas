## Approach

Three steps: a row for every calendar day, a debit total per day, then an average over each run
of seven rows.

The transactions only have rows for days when something happened, so the days come from
`generate_series` instead, starting on **23 February** so that 1 March has six days behind it. A
`LEFT JOIN` to the debits keeps the quiet days, and `COALESCE(SUM(t.amount), 0)` turns their
missing total into `0`.

With exactly one row per day, "this day and the six before it" is a frame of seven rows:

```sql
AVG(debit_total) OVER (ORDER BY day ROWS BETWEEN 6 PRECEDING AND CURRENT ROW)
```

Only after averaging is the result cut down to March. A `WHERE day >= '2025-03-01'` in the same
`SELECT` as the window function would run first, and the February rows would never reach the
window.

## Common mistakes

- **No calendar.** Grouping the debits by `posted_at::date` gives rows only for days that had
  debits. Quiet days go missing from the output, and `6 PRECEDING` then reaches back six *busy*
  days, which can span weeks.
- **A `RANGE` frame over the busy days only.** `RANGE BETWEEN INTERVAL '6 days' PRECEDING` picks
  the right dates, but `AVG` divides by the rows it finds: three busy days in a week are averaged
  over 3, not 7. (Dividing a `SUM` by 7 would fix the busy days, but the quiet days still have no
  row.)
- **No frame clause.** With `ORDER BY`, the default frame is `RANGE BETWEEN UNBOUNDED PRECEDING
  AND CURRENT ROW`: a running average since the first day, not a moving one.
- **`7 PRECEDING`.** The frame includes the current row, so seven preceding rows make eight days.
- **A March-only calendar.** The windows for 1 to 6 March then hold one to six days, and late
  February's spending is ignored.
- **Averaging the payments.** `AVG(amount)` over the transactions in the window is the typical
  payment size. The question asks for the average *daily total*, which is the week's total
  divided by 7.

## In an interview

Say out loud what happens to days with no data, and to the first days of the period. "Seven-day
average" has at least three readings (seven rows, seven calendar days, or only the days with
data), and a calendar table is how you make the query match the one you mean.
