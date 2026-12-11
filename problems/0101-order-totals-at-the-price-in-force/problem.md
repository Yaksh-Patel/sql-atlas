---
id: 101
slug: order-totals-at-the-price-in-force
title: Order totals at the price in force
difficulty: medium
categories: [joins, dates, nulls, aggregation]
domain: e-commerce
ordered: false
hints:
  - Each order line needs the one row of its product's price history whose period contains the moment the order was placed. That is a join on the product plus a condition comparing `ordered_at` with the period's two ends.
  - A period includes its start and excludes its end, so the two ends need different tests; a test that includes both ends matches two periods at the moment of a change. The current price has `valid_to` NULL, and a comparison with NULL is never true, so that case needs its own branch.
  - "JOIN price_history p ON p.product_id = i.product_id AND o.ordered_at >= p.valid_from AND (p.valid_to IS NULL OR o.ordered_at < p.valid_to), then SUM(i.quantity * p.price) per order."
added: 2026-12-10
---

Lantern & Loom's order lines record what was bought and how many, but not the price. Prices live
in `price_history`, which keeps every price each product has ever had. Finance wants the **total
of every order at the prices in force when it was placed**.

Each row of `price_history` is one period with one price for one product, from `valid_from` up
to, but not including, `valid_to`. A blank (NULL) `valid_to` means the price is still current,
with no end. Prices can change at any time of day, and can go down for a sale and back up again.
Every order line falls inside exactly one period of its product.

An order is priced at its `ordered_at`. A line costs its quantity times its price, and an order's
total is the sum of its lines. For example, if a product's price goes from 8.00 to 9.50 at 14:00
on 3 June, three of it ordered at exactly 14:00 that day cost 28.50, and three ordered at 13:59
cost 24.00.

| Column | Meaning |
|---|---|
| `order_id` | the order |
| `ordered_at` | when it was placed, the timestamp as stored |
| `total` | the sum of its lines, each at the price in force when the order was placed (prices are exact, so no rounding) |

One row per order. Row order doesn't matter.
