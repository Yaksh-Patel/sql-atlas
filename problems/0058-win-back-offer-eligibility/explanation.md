## Approach

There is nothing to group or join for the output; each rule is one condition in `WHERE`, and
four of them have a catch.

The window is written as a half-open range, so the time of day can't matter: everything on
2 April is before midnight on 3 April.

```sql
c.last_order_at >= '2026-01-02' AND c.last_order_at < '2026-04-03'
```

The unsubscribe rule has to name the NULL case, because a comparison with NULL is never true:
`(c.unsubscribed_at IS NULL OR c.unsubscribed_at >= '2026-07-01')`. Consent is the opposite:
`AND c.marketing_opt_in` keeps only `true`, and NULL drops out on its own. The area rule is an
OR inside a list of ANDs, so it gets its own brackets: `(c.country IN ('GB', 'IE') OR
c.is_vip)`.

Suppression is an anti-join. `NOT EXISTS` asks "is there a row for this customer?", and a row
with a NULL `customer_id` simply never matches:

```sql
AND NOT EXISTS (SELECT 1 FROM suppression_list s WHERE s.customer_id = c.customer_id)
```

The alternatives write the anti-join as `LEFT JOIN … WHERE s.customer_id IS NULL`, or keep
`NOT IN` but filter the NULLs out of the subquery, and measure the window in days with
`DATE '2026-07-01' - last_order_at::date BETWEEN 90 AND 180`.

## Common mistakes

- **No brackets around the OR.** AND binds tighter than OR, so `… AND country IN ('GB', 'IE')
  OR is_vip AND NOT EXISTS (…)` means "(every rule but suppression, in GB or IE) or (a VIP who
  isn't suppressed)". A VIP who hasn't ordered for a year gets the email, and so does a
  suppressed customer in GB.
- **`NOT IN` with a NULL in the list.** `5001 NOT IN (5009, NULL)` is not false but unknown,
  because 5001 might equal the unknown value. Every customer gets unknown, and the result is
  empty.
- **`BETWEEN '2026-01-02' AND '2026-04-02'`.** The upper end is the timestamp
  `2026-04-02 00:00:00`, so an order at 16:45 that day is outside the range.
- **`marketing_opt_in IS NOT FALSE`** (or `COALESCE(marketing_opt_in, true)`). It treats a
  customer who was never asked as one who said yes.
- **`NOT (unsubscribed_at < '2026-07-01')`.** For a customer who never unsubscribed it is
  `NOT NULL`, which is still NULL, so they are dropped. `unsubscribed_at IS NULL` on its own is
  wrong the other way: it drops the customers who unsubscribed after the report date.
- **No `ORDER BY`.** Without it, rows come back in whatever order the table happens to be read.

## In an interview

Mention that `NOT IN` against a nullable column is a classic production bug: the query worked
for months, then one unmatched row arrived and the campaign list went empty without any error.
`NOT EXISTS` is safe whatever the data. Also say how the report date is pinned (a fixed
timestamp rather than `now()`), so the list can be rebuilt later and give the same answer.
