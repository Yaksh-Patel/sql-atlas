## Approach

Filter to delivered orders in `WHERE`, then group. Two details carry the problem: a NULL payment
method has to become the label `unknown` before it is shown, and every delivered order must be
counted, including those with no method:

```sql
COALESCE(payment_method, 'unknown') AS payment_method,
COUNT(*)                            AS orders
```

Grouping by the raw `payment_method` also works: `GROUP BY` puts all NULLs into one group, and
the `COALESCE` in the `SELECT` labels it.

## Common mistakes

- **No status filter, or `status <> 'cancelled'`.** Pending, shipped and returned orders are not
  delivered. Filter on the value you want, not on one value you don't.
- **Leaving NULL as NULL.** The statement asks for the label `unknown`, so a NULL group is a
  wrong value.
- **`COUNT(payment_method)`.** `COUNT(column)` skips NULLs, so the `unknown` group would show 0
  orders. `COUNT(*)` counts rows.
- **`COUNT(DISTINCT customer_id)`.** That counts customers. A repeat customer places several
  orders.

## In an interview

Say out loud what `COUNT(*)` and `COUNT(column)` each count. Interviewers often add a NULL to see
whether you notice the difference.
