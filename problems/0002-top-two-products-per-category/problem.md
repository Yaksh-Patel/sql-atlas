---
id: 2
slug: top-two-products-per-category
title: Top-two revenue products in each category
difficulty: medium
categories: [joins, aggregation, window-functions, ranking]
domain: e-commerce
ordered: false
hints:
  - First compute each product's revenue with a join and GROUP BY, then rank within each category.
  - Ties must all be kept, and a tie must not use up a place. Which ranking function does that?
  - DENSE_RANK() OVER (PARTITION BY category ORDER BY revenue DESC) <= 2
added: 2026-12-05
---

The merchandising team is planning shelf space and wants the best sellers in every category.

A product's **revenue** is the sum of `quantity * unit_price` over all of its rows in
`order_items` (`unit_price` is the price actually paid, after any discount; it can differ from the
catalogue's `list_price`). Products that have never been sold have no revenue and must be left
out.

For each `category`, return every product whose revenue is **one of the two highest distinct
revenue amounts** in that category. Ties are all kept: if two products tie for the highest
revenue and a third has the next highest, all three are returned.

**Output columns**, in this order:

| Column | Meaning |
|---|---|
| `category` | the product's category |
| `product_id` | the product |
| `revenue` | the product's total revenue |

Row order doesn't matter.
