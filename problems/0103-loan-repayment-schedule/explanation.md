## Approach

Most recursive CTEs walk a tree. This one walks **time**: each row is a month, and the next row
is computed from it. A formula for month *n* won't do, because rounding the interest to the
penny every month changes every balance after it, a penny at a time.

Start the recursion at payment 0, the day of issue, with only a balance (the principal). Each
recursive step joins the previous row back to its loan and works out one month:

```sql
CROSS JOIN LATERAL (SELECT ROUND(s.balance_after * l.annual_rate / 1200, 2) AS interest) AS m
...
LEAST(l.monthly_payment, s.balance_after + m.interest)        -- payment
WHERE s.balance_after > 0                                      -- stop at zero
```

- The `LATERAL` subquery names the rounded interest once, so the payment and the new balance
  both use the same rounded figure.
- `LEAST` is the "last payment is smaller" rule in one word: pay the instalment, or everything
  owed if that is less. The balance after it is then never negative, and it is exactly 0 on the
  last line.
- `WHERE s.balance_after > 0` stops the recursion: a paid-off row produces no next row.

The anchor's columns set the types of the whole CTE, so the principal is cast to plain
`numeric` (the recursive step's sums are `numeric` without a scale, and Postgres insists the two
match). Finally drop payment 0 and work out each due date from the issue date:
`(issued_on + payment_no * INTERVAL '1 month')::date`. Adding an interval to a date gives a
timestamp, hence the cast.

## Common mistakes

- **Rounding only at the end.** Keeping the exact interest in the balance and rounding just
  the printed columns drifts by a penny here and there over a long loan, and the last payment
  comes out different. The bank charges rounded interest, so the rounding belongs inside the
  recursion.
- **Always taking the full instalment.** Recursing `WHERE balance > 0` while always paying the
  `monthly_payment` overshoots: the last line shows a negative balance.
- **Paying off the balance without its last interest.** `LEAST(monthly_payment, balance)` closes
  the loan a few pence short: the final month's interest is charged but never paid.
- **Deciding the last payment before adding the interest.** "If the balance is under the
  instalment, pay it all" goes wrong when the balance is just under the instalment but the
  balance plus interest is over it. Then the instalment is due, and a small final payment
  follows a month later.
- **Stepping due dates from the previous one.** `due_on + INTERVAL '1 month'` in the recursion
  is stuck on the 28th or 29th for good after February, and on the 30th after a 30-day month.
  `issued_on + n months` always goes back to the issue day.

## In an interview

Say why it has to be recursive (rounding each month makes the balance path-dependent) and how
the recursion ends; interviewers like to hear that you thought about termination, since a
step that never reaches 0 runs until the server stops it. Here the terms guarantee it: the
instalment is more than the interest, so the balance falls every month. Mention too that real
lenders often fix the instalment with the annuity formula and accept that the last one differs;
that difference is exactly what this schedule shows.
