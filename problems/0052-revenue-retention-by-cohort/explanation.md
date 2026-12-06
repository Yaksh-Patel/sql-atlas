## Approach

Build it in layers, each one a CTE.

1. **Paid rows per viewer.** Join `payments` to `subscriptions` for the `viewer_id` and keep only
   `amount_pence > 0`. Everything after this works on viewers, not subscriptions, and never sees a
   refund.
2. **Cohorts.** One row per viewer: `date_trunc('month', MIN(paid_at))::date AS cohort_month`.
   Because it is grouped by viewer, a comeback or a plan change can't start a second cohort.
3. **Month number.** Join every paid row back to its viewer's cohort and count calendar months
   between the two from the year and the month alone, so the day of the month never matters and
   December to January is 1:

```sql
(EXTRACT(YEAR FROM p.paid_at) - EXTRACT(YEAR FROM c.cohort_month)) * 12
  + (EXTRACT(MONTH FROM p.paid_at) - EXTRACT(MONTH FROM c.cohort_month)) AS month_number
```

   `age(date_trunc('month', paid_at), cohort_month)` gives the same count through its year and
   month fields.
4. **Pivot.** `GROUP BY cohort_month` with `COUNT(DISTINCT viewer_id)` for the size and one
   filtered sum per month, `COALESCE`d to 0 so a quiet month is 0 rather than NULL.
5. **NULL or a number.** The last month of data is `date_trunc('month', MAX(paid_at))` over the
   same paid rows. Each column is a `CASE` that only computes the percentage when that month has
   started:

```sql
CASE WHEN m.cohort_month + interval '1 month' <= d.last_month
     THEN ROUND(100.0 * m.rev_1 / m.rev_0, 1) END AS month_1
```

Month-0 revenue is never 0, since every viewer in a cohort made their first payment in month 0,
so the division is safe. The other shape builds the grid first: every cohort crossed with
`generate_series(0, 3)`, the payments in each calendar month left-joined in, then the long rows
pivoted with `MAX(pct) FILTER (WHERE month_number = 1)`.

## Common mistakes

- **Thirty-day months.** `(paid_at::date - cohort_month) / 30` puts a payment on 31 January into
  month 1 of a January cohort and one on 1 March into month 0 of a February cohort: February is 28
  days and January 31. Monthly billing on the same day each month keeps crossing those edges.
- **Cohort from `started_at`.** The free trial means a subscription started on 28 May is often
  first paid in June. Grouping by the start month puts that viewer in May, where they paid nothing
  in "month 0".
- **Netting off refunds.** The statement asks for gross takings. A refund in month 1 pulls that
  month down, and a refund dated after the last payment makes the data look a month longer, so a
  month that should be NULL shows a number.
- **0.0 for every missing month.** `COALESCE` alone can't tell "nobody paid" from "that month
  hasn't happened yet". Only months up to the last month of data are 0.0; later ones are NULL.
  (The opposite slip, a `FILTER` sum with no `COALESCE`, leaves NULL in quiet months that are
  inside the data.)
- **Integer division.** `amount_pence` is an integer and so is its sum, so `100 * rev_1 / rev_0`
  truncates: 3297 out of 2297 comes out as 143 instead of 143.5. Write `100.0`.
- **One cohort per subscription.** `MIN(paid_at) … GROUP BY subscription_id` makes a viewer who
  came back, or changed plan, a new member of a later cohort, so their original cohort loses that
  revenue and the later one gains a subscriber.
- **Dividing by the cohort size.** Revenue per subscriber is a different metric. Each month's
  revenue is compared with month-0 revenue, which is why `month_0` is always 100.0.

## In an interview

Pin the definitions down before writing anything: which event defines the cohort (sign-up, first
payment), gross or net of refunds, and what an empty cell means. Then mention that revenue
retention can rise above 100% when customers upgrade, which logo retention (counting subscribers)
never does, and that the most recent cohorts are incomplete, which is why their later cells are
NULL rather than 0.
