---
id: 35
slug: products-bought-together
title: Products bought together
difficulty: hard
categories: [self-joins, aggregation, ranking]
domain: e-commerce
ordered: true
hints:
  - Reduce the delivered orders to one row per order and product first. Then join that set to itself on the order to find pairs.
  - Joining on b.product_id <> a.product_id finds every pair twice, and with no product condition at all each product also pairs with itself. Keep only the rows where the left product has the lower id.
  - You need three counts, all from delivered orders. Compute lift in numeric, e.g. ROUND(orders_together * delivered_orders::numeric / (orders_with_a * orders_with_b), 2).
added: 2026-12-06
---

Lantern & Loom's merchandising team wants "often bought together" suggestions on product pages.
They want the pairs of products that most often land in the **same order**, along with each
pair's **lift**, which shows whether the pair turns up together more often than chance alone would give.

Only **delivered** orders count (`status = 'delivered'`). Ignore orders with any other status
completely: their lines don't count towards pairs, towards a product's order count or towards the
total. Every order has at least one line in `order_items`.

An order can list the same product on **more than one line** (a quantity split over two lines,
say). It is still one order containing that product. Quantities and prices don't matter here.

For two **different** products A and B, where A has the lower `product_id`:

- `orders_together`: the number of delivered orders containing both A and B.
- `orders_with_a`, `orders_with_b`: the number of delivered orders containing A (or B), with or without the other product.
- `delivered_orders`: the total number of delivered orders, including single-product ones.
- **lift** = `orders_together × delivered_orders / (orders_with_a × orders_with_b)`, computed
  without integer truncation and rounded with `ROUND(…, 2)`. A lift above 1 means the two
  products are bought together more often than chance would give.

Return the **top 5 pairs** ranked by `orders_together` descending, then the rounded `lift`
descending, then `product_a` ascending, then `product_b` ascending. If fewer than five pairs
exist, return them all. If none exist, return no rows. Each unordered pair appears at most once
and a product is never paired with itself.

**Output columns**, in this order:

| Column | Meaning |
|---|---|
| `product_a` | the lower `product_id` of the pair |
| `product_b` | the higher `product_id` of the pair |
| `orders_together` | delivered orders containing both, an integer |
| `lift` | the pair's lift as a `numeric` with two decimal places, e.g. `1.50` |

Order the rows by `orders_together DESC, lift DESC, product_a, product_b`.
