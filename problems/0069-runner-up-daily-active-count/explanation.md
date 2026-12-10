## Approach

"Second-highest distinct value" is the same as "the highest value below the top":

```sql
WHERE active_users < (SELECT MAX(active_users) FROM daily_actives)
```

The subquery finds the top count. The outer `MAX(active_users)` then looks only at smaller
counts, so every day that tied for the top is dropped at once; that's what makes it the second
*distinct* value. NULL days drop out on their own: `MAX` ignores NULLs, and `NULL < …` is not
true.

The outer query is an aggregate with no `GROUP BY`, so it returns **exactly one row** whatever the
data: when nothing is below the top (one day, every day equal, or no days at all, where the
subquery is NULL too), `MAX` over no rows is NULL. That's the one-row-with-NULL the dashboard tile
needs.

`LIMIT 1 OFFSET 1` over `DISTINCT` counts works too, if you skip NULLs and wrap it in a scalar
subquery: `SELECT (SELECT … LIMIT 1 OFFSET 1) AS runner_up_dau`. A scalar subquery that finds no
row is NULL, so the outer `SELECT` still returns one row.

## Common mistakes

- **`LIMIT 1 OFFSET 1` without `DISTINCT`.** It skips one *row*, not one value. When the top
  count happened on two days, the second row is the top count again.
- **Returning no row.** `SELECT DISTINCT … LIMIT 1 OFFSET 1` on its own, or `WHERE
  DENSE_RANK() … = 2` on its own, is right whenever a runner-up exists, and returns an empty
  result when it doesn't. The tile needs a row with NULL.
- **`RANK()` instead of `DENSE_RANK()`.** `RANK` skips after a tie: two days at the top are both
  1, and the next count is 3. Filtering on rank 2 finds nothing.
- **Forgetting the NULL days.** In Postgres a descending sort puts NULL first, so in
  `ORDER BY active_users DESC` the NULL day is in position 1 and `OFFSET 1` lands on the top count.
  Filter `active_users IS NOT NULL` or write `NULLS LAST`. (`DENSE_RANK` has the same problem:
  NULL gets rank 1.)

## In an interview

Ask what should come back when there is no second value, and say that the shape of the result
(no rows vs one NULL row) is part of the answer: a dashboard or a downstream join usually expects
the row. The `MAX(…) WHERE x < (SELECT MAX(x))` form only reaches the 2nd value; for the Nth,
`DENSE_RANK` (with NULLs filtered) inside an aggregate or scalar subquery generalises.
