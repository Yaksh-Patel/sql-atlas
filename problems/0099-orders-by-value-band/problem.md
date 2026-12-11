---
id: 99
slug: orders-by-value-band
title: Orders by value band, empty bands included
difficulty: easy
categories: [aggregation, case-when, joins]
domain: e-commerce
ordered: true
hints:
  - "Give each order the start of its band first: divide the amount by 25, round down, multiply back by 25. Anything from 200 up belongs to one band, so cap that start at 200."
  - A band with no orders has no rows to group, so grouping `orders` can never produce it. Make the list of nine band starts yourself (0, 25, …, 200), attach the orders to it in a way that keeps unmatched bands, then count something that is NULL when nothing matched.
  - "generate_series(0, 200, 25) AS band_from on one side, LEAST(floor(amount / 25) * 25, 200) on the other, and COUNT(o.order_id), not COUNT(*)."
added: 2026-12-10
---

Lantern & Loom is deciding where to set its free-delivery threshold, and the trading team wants a
quick picture of how order values are spread across **£25 bands**.

The bands are 0 to 25, 25 to 50 and so on up to 175 to 200, then one open band for everything
from 200 up: nine bands in all. A band includes its lower edge and not its upper edge. For
example, an order of 24.99 is in `0-25`, one of exactly 25.00 is in `25-50`, and orders of 200.00
and 480.00 are both in `200+`.

Count the orders in each band. Every order counts, whatever its amount.

| Column | Meaning |
|---|---|
| `band` | the band's label, as text: its lower and upper edges in whole pounds joined by a hyphen (`0-25`, `25-50`, …, `175-200`), or `200+` for the top band |
| `orders` | the number of orders in the band; 0 if none |

Always exactly nine rows, one per band, even when a band (or the whole table) has no orders.
Order from the lowest band to the highest, `0-25` first and `200+` last.
