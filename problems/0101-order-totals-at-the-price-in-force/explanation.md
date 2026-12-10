## Approach

This is an **as-of join**: each order line is matched to the row of its product's price history
that was in force at the moment the order was placed. The periods are half-open, start included
and end not, so the test is `>=` on `valid_from` and `<` on `valid_to`. The current price has no
end, and `ordered_at < NULL` is NULL (never true), so the open end gets its own branch:

```sql
JOIN price_history p
  ON p.product_id = i.product_id
 AND o.ordered_at >= p.valid_from
 AND (p.valid_to IS NULL OR o.ordered_at < p.valid_to)
```

Half-open periods are what make a change unambiguous. At the exact moment of a change the old
row's `valid_to` and the new row's `valid_from` are equal; `<` rules the old row out and `>=`
lets the new one in, so every line matches exactly one period. Then add up
`quantity * price` per order.

Other correct forms: Postgres range types do the same test in one operator,
`tsrange(valid_from, valid_to, '[)') @> ordered_at` (a NULL upper bound means no end). Or ignore
`valid_to` and take the product's latest price that started at or before the order, with
`ORDER BY valid_from DESC LIMIT 1` in a `LATERAL` subquery. That one is only right because no
line falls in a gap off sale: an order in a gap would quietly get the last price before it.

## Common mistakes

- **Forgetting that `valid_to` can be NULL.** `ordered_at < valid_to` is never true for the
  current price, so every line at today's price drops out of the inner join, and an order made
  only of such lines disappears.
- **`BETWEEN valid_from AND valid_to`.** `BETWEEN` includes both ends, so an order at the exact
  moment of a change matches the old price and the new one, and the line is counted twice.
- **The edges the wrong way round.** `> valid_from AND <= valid_to` gives an order at the moment
  of a change the old price, and an order at a product's very first price no price at all.
- **Today's price.** Joining only the row with `valid_to IS NULL` prices old orders at the
  current price. It's the most common real-world version of this bug, because it works on the
  day the report is written.
- **`AND` and `OR` without brackets.** `ordered_at >= valid_from AND ordered_at < valid_to OR
  valid_to IS NULL` reads as `(… AND …) OR valid_to IS NULL`, so the current price matches every
  order of the product, however old, and those lines are counted twice.
- **Comparing dates.** `ordered_at::date` against `valid_from::date` treats a change made at
  14:00 as if it had happened at midnight, so orders from that morning get the new price.

## In an interview

Ask how the history marks the current row (NULL, a far-future date like 9999-12-31, or an
`is_current` flag) and whether `valid_to` is included or not; both differ between systems. Then
say what you rely on: no overlapping periods (or a line would be counted twice) and no order in
a gap (or it would vanish from an inner join).
