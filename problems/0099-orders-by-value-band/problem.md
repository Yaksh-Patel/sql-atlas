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
  - "A band with no orders has no rows to group, so it can't come out of a GROUP BY on `orders`. Make the list of nine band starts yourself (0, 25, …, 200) and LEFT JOIN the orders onto it, then count something that is NULL when nothing matched."
  - "generate_series(0, 200, 25) AS band_from on one side, LEAST(floor(amount / 25) * 25, 200) on the other, and COUNT(o.order_id), not COUNT(*)."
added: 2026-12-10
---

Lantern & Loom is deciding where to set its free-delivery threshold, and the trading team wants
a quick picture of how order values are spread. Split the orders into **£25 bands** and count the
orders in each.

- The bands are 0–25, 25–50, 50–75, and so on up to 175–200, and then one open band for
  everything from **200 up**: nine bands in all.
- A band **includes its lower edge and not its upper edge**, so an order of exactly 25.00 is in
  the 25–50 band, not 0–25, and an order of exactly 200.00 is in the top band. An order of 24.99
  is in 0–25.
- Every order in `orders` counts, whatever its amount (amounts are always above 0).
- **Every band appears**, even when no order falls in it: its count is then `0`. When the table
  is empty, all nine bands show `0`.

**Output columns**, in this order:

| Column | Meaning |
|---|---|
| `band` | the band's label as `text`: its lower and upper edge in whole pounds joined by a hyphen, with no spaces or £ sign (`'0-25'`, `'25-50'`, …, `'175-200'`), and `'200+'` for the top band |
| `orders` | the number of orders in the band |

Return exactly **nine rows**, ordered from the **lowest band to the highest** (`0-25` first,
`200+` last). Note that this is not the alphabetical order of the labels.
