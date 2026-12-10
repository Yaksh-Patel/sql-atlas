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
  - A period runs from `valid_from` (included) up to `valid_to` (not included), so use `>=` on one end and `<` on the other, never `BETWEEN`. The current price has `valid_to` NULL, and a comparison with NULL is never true, so that case needs its own branch.
  - "JOIN price_history p ON p.product_id = i.product_id AND o.ordered_at >= p.valid_from AND (p.valid_to IS NULL OR o.ordered_at < p.valid_to), then SUM(i.quantity * p.price) per order."
added: 2026-12-10
---

Lantern & Loom's order lines record what was bought and how many, but not the price. Prices
live in `price_history`, which keeps every price each product has ever had. Finance wants the
**total of every order at the prices in force when it was placed**.

Each row of `price_history` is one period with one price for one product:

- The period starts at `valid_from`, **included**, and ends at `valid_to`, **not included**.
  When a price changes, the old row's `valid_to` and the new row's `valid_from` are the same
  moment, so an order placed **at exactly that moment** takes the **new** price.
- `valid_to` is **NULL** for a price that is **still current**: it applies from `valid_from` on,
  with no end.
- Prices can change at any time of day, not only at midnight, and can go down for a sale and
  back up again.
- A product's periods never overlap. A product taken off sale for a while has a gap between two
  periods, and a product that is no longer sold has no current row. You can rely on every order
  line falling inside **exactly one** period of its product.

An order is priced at its `ordered_at`. A line costs `quantity × price`, and the order's total is
the sum of its lines. Every order has at least one line, and a product appears at most once in an
order.

**Output columns**, in this order:

| Column | Meaning |
|---|---|
| `order_id` | the order |
| `ordered_at` | when it was placed, the `timestamp` as stored |
| `total` | the sum of `quantity × price` over its lines, each at the price in force at `ordered_at` |

Prices are exact, so no rounding is needed. Return **one row per order**. Row order doesn't
matter.
