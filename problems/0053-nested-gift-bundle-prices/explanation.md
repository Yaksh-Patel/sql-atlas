## Approach

This is a bill of materials: a tree of "contains" links whose depth isn't known in advance, so a
**recursive CTE** has to open the bundles, one level per round, until a round finds nothing new.

Each row of the recursion says "one of `bundle_id` holds `units` of `component_id`". The anchor is
`bundle_components` itself. The recursive step opens a component that is itself a bundle, keeps
the bundle it started from, and **multiplies** the count:

```sql
SELECT c.bundle_id, bc.component_id, c.units * bc.quantity
FROM contents c JOIN bundle_components bc ON bc.bundle_id = c.component_id
```

Because the anchor starts from every bundle at once, the walk produces the full contents of every
bundle, inner ones included. It ends because there are no cycles: every walk runs out at items,
which never appear as a `bundle_id`.

Then keep only the rows that are items (a nested bundle has been opened and adds nothing itself),
and aggregate per bundle, starting from `products` with a `LEFT JOIN` so that a bundle with no
items gets a row:

```sql
CASE WHEN COUNT(i.item_id) > COUNT(i.list_price) THEN NULL
     ELSE COALESCE(SUM(i.units * i.list_price), 0) END
```

`COUNT(column)` skips NULLs, so the two counts differ exactly when an unpriced item is inside.
For an empty bundle both counts are 0 (the `LEFT JOIN` row has a NULL `item_id`), and `COALESCE`
turns the sum over nothing into `0`. Prices are `numeric(10,2)` and quantities whole, so the sum
is exact to the penny with no rounding.

## Common mistakes

- **Using only the last quantity.** Carrying `bc.quantity` down the walk instead of
  `c.units * bc.quantity` counts a box of 5 cards taken twice as 5 cards, not 10.
- **`UNION` instead of `UNION ALL`.** `UNION` removes duplicate rows, and the same item reached
  along two routes with the same count is two identical rows (`bundle, item, 2`). They are two
  real lots, so one of them is lost. In a recursive CTE `UNION` is for stopping on repeats; there
  are none to stop on here.
- **Losing empty bundles.** Starting from the items found inside bundles, with inner joins, gives
  no row at all to a bundle with nothing inside it, or with only empty bundles inside it.
- **Letting `SUM` skip the NULL prices.** `SUM` ignores NULLs, so a bundle with an unpriced item
  shows the price of everything else, which looks real but is too low.
- **Stopping one level down.** Joining `bundle_components` to `products` once prices a nested
  bundle at its own `list_price`, which is what it sells for, not what is inside it.
- **Joining the wrong way round.** Matching the next step on `bc.component_id` instead of
  `bc.bundle_id` climbs to the bundles that *contain* a nested bundle rather than opening it, so
  only the loose items are counted.

Not one of the traps above, but worth knowing: if you keep every row of the walk and add up
`units * list_price` without keeping only items, each nested bundle's own price is counted on top
of its contents.

## In an interview

Say how the recursion ends before writing it: here the statement guarantees no cycles. With real
product data you would guard against a bad record (a bundle listed inside itself) by carrying the
path in an array and refusing to revisit an id, or with Postgres's `CYCLE` clause. `UNION` is not
a guard here: it only stops a loop whose quantities are all 1, because any larger quantity changes
the count on every lap, so no row ever repeats.
