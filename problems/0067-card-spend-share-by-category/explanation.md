## Approach

Filter to October's card purchases in `WHERE`, group by category, and divide each group's total
by the total of all the groups. The grand total comes from a window function over the grouped
rows:

```sql
ROUND(100 * SUM(amount) / SUM(SUM(amount)) OVER (), 1) AS share_pct
```

Window functions run after `GROUP BY`, so the inner `SUM(amount)` is one category's total and
`SUM(…) OVER ()` adds those totals up across every row of the result. An empty `OVER ()` means one
window holding all rows. Because the window only sees rows that survived `WHERE`, the denominator
automatically follows the same rules as the numerator: same month, debits only, card purchases
only.

`amount` is `numeric`, so the division keeps its decimals. With integer money (pence in an
`int`), `100 * a / b` would truncate; there you'd write `100.0`. Multiply before dividing or after,
but round only once, at the end.

The month filter is a half-open range, `posted_at >= '2025-10-01' AND posted_at < '2025-11-01'`,
which takes every moment of 31 October and nothing from 1 November.

## Common mistakes

- **Dividing by the whole table.** `(SELECT SUM(amount) FROM transactions)` adds up every month,
  every refund, salary and transfer. The shares come out far too small. The denominator must
  pass the same filters as the numerator, which the window gives you for free.
- **Counting purchases.** `COUNT(*)` gives each category's share of transactions: ten coffees
  outweigh one flight.
- **Refunds.** Dropping the `direction` filter adds refunds as if they were more spending;
  netting them (`CASE … ELSE -amount`) answers a different question. The statement ignores them.
- **Non-card debits.** Without `merchant_category IS NOT NULL`, rent and transfers become a NULL
  category that also inflates the total.
- **`BETWEEN '2025-10-01' AND '2025-10-31'`.** The upper bound is midnight at the *start* of
  31 October, so the last day is lost.

## In an interview

Mention that `SUM(SUM(x)) OVER ()` looks odd but is the standard way to get "share of total"
in one pass, and that the CTE-plus-subquery version is just as correct if it reads more clearly.
If the shares must add up to exactly 100 on a chart, say that rounding each one separately can't
promise that, and that the usual fix is to round in the presentation layer with a
largest-remainder rule.
