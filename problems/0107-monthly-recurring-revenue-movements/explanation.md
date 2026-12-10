## Approach

An MRR bridge compares every subscriber's MRR this month with their MRR last month and sorts the
difference into five buckets. The hard part is having a "last month" row to compare with when
the subscriber paid nothing, so build the data in layers.

1. **One MRR per viewer per month.** Join `payments` to `subscriptions` for the `viewer_id`, drop
   refunds (`amount_pence > 0`), and keep each viewer's last charge in each calendar month:

```sql
SELECT DISTINCT ON (viewer_id, month) viewer_id, month, amount_pence AS mrr
FROM charges
ORDER BY viewer_id, month, paid_at DESC
```

   Working per viewer is what makes a plan change an expansion rather than one subscription
   leaving and another arriving. Taking the last charge, not the sum, is what makes an upgrade
   month count the new price once.
2. **Fill the gaps.** A calendar of months runs from the earliest to the latest paid month
   (`generate_series(MIN(month), MAX(month), interval '1 month')`). Join every viewer to every
   calendar month from their own first paid month on, and `LEFT JOIN` their MRR, with
   `COALESCE(v.mrr, 0)`. Now every viewer has one row per month, so the month before is always
   the previous row, however long the gap, and whichever year it is in.
3. **Compare with the month before.** `LAG(mrr, 1, 0) OVER (PARTITION BY viewer_id ORDER BY month)`
   is last month's MRR (0 before the first month). Each bucket is then a filtered sum per month:
   churn is `prev_mrr` where `mrr = 0`, expansion is `mrr - prev_mrr` where both are positive and
   it grew, and so on. New and reactivated both go from 0 to positive; the difference is whether
   the month is the viewer's first:

```sql
COALESCE(SUM(mrr) FILTER (WHERE prev_mrr = 0 AND mrr > 0 AND month > first_month), 0) AS reactivated_mrr
```

   `closing_mrr` is `SUM(mrr)`. Because the grid stops at the last month of data, nobody churns
   in a month that hasn't happened, and because the calendar has every month, a month in which
   nothing happened still has a row.

Other routes work. You can skip the grid: full-join each viewer's paid months to the same
viewer's months shifted by one (`prev.month = cur.month - interval '1 month'`), so a paid month
with no paid month after it produces a churn row for the month after; then drop rows past the
end of the data. Or use `LAG(month)` and `LEAD(month)` over the paid months only, and check
whether the neighbour is exactly one month away: if the previous paid month is further back, it
is a reactivation, and if the next one is, the month after this one is a churn.

## Common mistakes

- **Back after a gap counted as new.** "New = paid nothing last month" is true of a returning
  subscriber too. New happens once per viewer, in their first paid month; every later return is
  reactivated.
- **Comparing with the previous paid month.** `LAG(mrr)` over the months a viewer paid steps
  straight over a gap: a subscriber who paid in November, skipped December and January and paid
  in February looks continuous, so the churn and the reactivation both vanish.
- **Churn in the month of the last payment.** A subscriber who paid on 3 March has paid for the
  service until early April. The revenue is lost in April, the first month without a charge, not
  in March.
- **Month arithmetic that ignores the year.** A `yyyymm` number minus 1 turns 202501 into 202500,
  not 202412 (and `EXTRACT(MONTH …) - 1` makes January's previous month 0). Across New Year every
  subscriber then churns and comes back in January. Date arithmetic,
  `month - interval '1 month'`, has no such edge.
- **Per subscription, not per viewer.** A plan change and a comeback both start a new
  subscription. Grouping by `subscription_id` books an upgrade as churn plus new, and a returning
  viewer as new.
- **Summing the month's charges.** In a month with a mid-month upgrade the viewer paid both the
  old renewal and the new plan, but their recurring revenue is the new plan's price. A `SUM`
  shows a spike that month and a contraction the next.

## In an interview

Write the identity on the board first: opening + new + expansion + reactivated − contraction −
churned = closing. It doubles as a test of your query, since every row has to satisfy it. Then
pin down the edge rules out loud: when churn is recorded (the month after the last payment, or
at the end of the paid period), whether a comeback is new or reactivated, and how a mid-month
plan change is priced. Teams differ on each, and the interviewer usually wants to hear that you
asked.
