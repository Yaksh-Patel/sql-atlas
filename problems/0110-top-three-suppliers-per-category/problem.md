---
id: 110
slug: top-three-suppliers-per-category
title: Top three suppliers per category
difficulty: medium
categories: [ranking, window-functions, aggregation, joins]
domain: e-commerce
ordered: true
hints:
  - "Two steps. First total each supplier's 2024 sales and units in each category, from the lines of `shipped` and `delivered` orders only: filter the orders before you add anything up. Then place the suppliers within each category and keep the first three."
  - "Exactly three places means no two suppliers may share one. A ranking that lets equal sales share a place would hand out a fourth award. Number the suppliers so that every tie is settled: by sales, then by units, then by the supplier id."
  - "ROW_NUMBER() OVER (PARTITION BY category ORDER BY sales DESC, units DESC, supplier_id) AS place, then keep the rows where place is 3 or less."
added: 2026-12-14
---

Lantern & Loom's supplier awards go to the three best-selling suppliers in each category: first,
second and third place. This year's awards cover orders placed in 2024.

A supplier's **sales** in a category add up the line values (`quantity` times `unit_price`) of its
products in that category, over the lines of orders placed in 2024 (00:00 on 1 January up to the
end of 31 December) whose `status` is `shipped` or `delivered`. Its **units** add up `quantity` on
the same lines. A supplier selling in two categories is placed in each on its sales there alone.

Within a category, suppliers are placed by sales, highest first. Equal sales go to the supplier
with more units, and equal units too to the lower `supplier_id`, so no two share a place. For
example, if in `garden` supplier 4 sold 1,020.00, suppliers 7 and 12 each sold 840.00 (30 and 36
units) and supplier 9 sold 600.00, the places are 4, 12 and 7, and supplier 9 gets no award.

| Column | Meaning |
|---|---|
| `category` | the category |
| `place` | 1, 2 or 3 |
| `supplier_id` | the supplier |
| `sales` | its 2024 sales in the category |
| `units` | its 2024 units in the category |

Up to three rows per category; fewer when fewer suppliers had sales there. Order by `category`
alphabetically, then by `place`.
