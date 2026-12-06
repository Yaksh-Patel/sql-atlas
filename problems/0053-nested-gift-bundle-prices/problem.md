---
id: 53
slug: nested-gift-bundle-prices
title: Pricing nested gift bundles
difficulty: hard
categories: [recursive-ctes, aggregation, nulls]
domain: e-commerce
ordered: false
hints:
  - "A bundle can hold other bundles, which can hold more bundles, to any depth, so a fixed number of joins can't open them all; a recursive CTE can. Carry two things through it: the bundle you started from, and how many of the current component one of that bundle holds."
  - "Opening a nested bundle multiplies: 2 boxes of 5 cards is 10 cards, so the count carried down is the running count times this row's `quantity`. And use UNION ALL: the same item reached along two routes is two separate lots of it."
  - "The recursive step is `SELECT c.bundle_id, bc.component_id, c.units * bc.quantity FROM contents c JOIN bundle_components bc ON bc.bundle_id = c.component_id`. Then keep only the rows that are items, LEFT JOIN every bundle to them so empty bundles keep a row, and remember that `COUNT(list_price)` skips the NULL prices that `SUM` would quietly ignore."
added: 2026-12-06
---

Lantern & Loom sells **gift bundles**: a tea set, a candlelit supper box, a grand hamper. The
buying team wants to print "worth X if bought separately" on each one, so for every bundle they
need the total price of everything inside it.

Every row of `products` is either an `item` or a `bundle` (`kind`). An item's `list_price` is
what it costs on its own; it is NULL for the odd item that hasn't been priced yet. A bundle's
`list_price` is what the bundle itself sells for; it plays no part in the answer.

`bundle_components` lists what goes into each bundle: `quantity` (always 1 or more) of
`component_id` per bundle `bundle_id`. A component can be an item or **another bundle**, and a
bundle can sit inside several other bundles. A bundle lists each component at most once. You can
rely on the following:

- No bundle contains itself, directly or through other bundles (there are no cycles).
- Only bundles appear as `bundle_id`; every id in both columns is in `products`.
- A bundle may have no components at all yet (it is still being put together).

A bundle's **contents price** is the sum, over every item it contains at any depth, of the
item's `list_price` times the number of that item in one bundle. Quantities multiply on the way
down: a hamper holding 2 notecard boxes of 5 cards each holds 10 notecards. The same item can
turn up along more than one route (loose in the bundle and inside a nested bundle, or inside two
different nested bundles); every route counts.

- A bundle with no items anywhere inside it (empty, or holding only empty bundles) has a
  contents price of `0`.
- If **any** item inside the bundle, at any depth, has a NULL `list_price`, the bundle's contents
  price is unknown: report NULL. This also applies to every bundle that contains such a bundle.

**Output columns**, in this order:

| Column | Meaning |
|---|---|
| `bundle_id` | the bundle's `product_id` |
| `name` | the bundle's name |
| `contents_price` | the contents price as a `numeric`, to the penny (for example `54.40`), or NULL as above |

Return one row per bundle, including empty ones; items get no row. Row order doesn't matter.
