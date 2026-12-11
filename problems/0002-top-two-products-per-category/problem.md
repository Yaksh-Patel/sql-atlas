---
id: 2
slug: top-two-products-per-category
title: Top-two revenue products in each category
difficulty: medium
categories: [joins, aggregation, window-functions, ranking]
domain: e-commerce
ordered: false
hints:
  - Work out each product's revenue first, from the price actually paid on each line times its quantity. Then compare a product only with the others in its own category.
  - Ties must all be kept, and a tie must not use up a place. Revenues of 300, 300 and 250 should be numbered 1, 1 and 2. Which ranking function does that?
  - DENSE_RANK() OVER (PARTITION BY category ORDER BY revenue DESC), kept where it is 1 or 2.
added: 2026-12-05
---

The merchandising team is planning shelf space and wants the best sellers in every category.

A product's **revenue** is the sum, over all of its rows in `order_items`, of `quantity` times
`unit_price`. `unit_price` is the price actually paid, after any discount, so it can differ from
the catalogue's `list_price`. A product that has never been sold has no revenue and is left out.

For each `category`, return every product whose revenue is one of the **two highest distinct
revenue amounts** in that category. Tied products share an amount, so all of them are kept. For
example, if a category's products made 300, 300, 250 and 100, its top two amounts are 300 and
250, and three products are returned.

| Column | Meaning |
|---|---|
| `category` | the product's category |
| `product_id` | the product |
| `revenue` | the product's total revenue |

One row per returned product. A category with only one or two sold products returns all of them.
Row order doesn't matter.
