---
id: 35
slug: products-bought-together
title: Products bought together
difficulty: hard
categories: [self-joins, aggregation, ranking]
domain: e-commerce
ordered: true
hints:
  - Reduce the delivered orders to one row per order and product first. Then match that set against itself on the order to find pairs.
  - Matching on "a different product" finds every pair twice; keep only the side where the left product has the lower id. All three counts are whole numbers, so make the lift division a decimal one before rounding.
  - "`JOIN baskets b ON b.order_id = a.order_id AND b.product_id > a.product_id`, and `ROUND(orders_together * delivered_orders::numeric / (orders_with_a * orders_with_b), 2)`."
added: 2026-12-06
---

Lantern & Loom's merchandising team wants "often bought together" suggestions on product pages:
the pairs of products that most often land in the same order, with each pair's **lift**, which
says whether the pair turns up together more often than chance would give.

Only orders with status `delivered` count; orders with any other status are ignored completely.
An order can list the same product on more than one line (a quantity split over two lines): it
is still one order containing that product. Quantities and prices don't matter.

For two different products A and B, with A the lower `product_id`:

- **orders together** is the number of delivered orders containing both;
- each product's **order count** is the number of delivered orders containing it, with or
  without the other;
- **lift** is orders together times the total number of delivered orders (single-product ones
  included), divided by the two order counts multiplied together, rounded to 2 decimal places.

For example, with 9 delivered orders, if 4 contain product 100, 4 contain product 101 and 3
contain both, the pair's lift is 3 × 9 over 4 × 4, which is 1.6875, so `1.69`.

Find the five pairs bought together most often.

| Column | Meaning |
|---|---|
| `product_a` | the lower `product_id` of the pair |
| `product_b` | the higher `product_id` of the pair |
| `orders_together` | the number of delivered orders containing both |
| `lift` | the pair's lift, rounded to 2 decimal places |

One row per pair, each pair once. Order by `orders_together`, highest first, then by `lift` as
shown (rounded), highest first, then by `product_a` and then `product_b`, lowest first, and keep
the first five rows. With fewer than five pairs, return them all; with none, return no rows.
