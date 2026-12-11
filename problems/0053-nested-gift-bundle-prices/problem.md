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
  - Opening a nested bundle multiplies (2 boxes of 5 cards is 10 cards), so the count carried down is the running count times this row's `quantity`. Keep duplicate rows in the recursion, because the same item reached along two routes is two separate lots of it. A plain sum quietly skips NULL prices.
  - "The recursive step is `SELECT c.bundle_id, bc.component_id, c.units * bc.quantity FROM contents c JOIN bundle_components bc ON bc.bundle_id = c.component_id`, joined with `UNION ALL`. Then compare `COUNT(item_id)` with `COUNT(list_price)` per bundle to spot an unpriced item."
added: 2026-12-06
---

Lantern & Loom sells **gift bundles**: a tea set, a candlelit supper box, a grand hamper. The
buying team wants to print "worth X if bought separately" on each one, so for every bundle they
need the total price of everything inside it.

Every row of `products` is an `item` or a `bundle` (`kind`). An item's `list_price` is its price
on its own, blank (NULL) if it hasn't been priced yet. A bundle's own `list_price` plays no part.

A row of `bundle_components` says one `bundle_id` holds `quantity` (1 or more) of
`component_id`. A component can be an item or another bundle, and a bundle can sit inside
several others. There are no cycles, and a bundle may have no components yet.

A bundle's **contents price** is the sum, over every item inside it at any depth, of the item's
`list_price` times how many of it one bundle holds. Quantities multiply on the way down, and an
item reached along several routes counts on every route.

For example, a Writer's retreat holds 2 notecard boxes of 5 cards each, one Tea for two (2 mugs
at 9.00 and a tea tin at 7.25) and 2 loose cards at 2.40. That is 12 cards at 2.40 plus 25.25 of
tea set: 54.05.

A bundle with no items anywhere inside it costs 0. If any item inside a bundle, at any depth, is
unpriced, its contents price is unknown (blank), and so is that of every bundle containing it.

Price every bundle's contents.

| Column | Meaning |
|---|---|
| `bundle_id` | the bundle's `product_id` |
| `name` | its name |
| `contents_price` | its contents price, exact to the penny (no rounding needed); blank (NULL) when unknown |

One row per bundle, including empty ones; items get no row. Row order doesn't matter.
