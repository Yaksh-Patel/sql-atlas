---
id: 1
slug: delivered-revenue-by-payment-method
title: Delivered revenue by payment method
difficulty: easy
categories: [filtering, aggregation, nulls]
domain: e-commerce
ordered: false
hints:
  - Filter first. Only orders whose status is exactly 'delivered' count.
  - Group by the payment method after replacing a missing one with 'unknown' (COALESCE).
  - COUNT(payment_method) skips NULLs, but COUNT(*) counts every row in the group.
added: 2026-12-05
---

The finance team wants to know how customers pay for the orders that actually reached them.

Using the `orders` table, consider **delivered orders only** (`status = 'delivered'`). For each
payment method, report how many of those orders used it and their total amount. Some orders have
no payment method recorded (`payment_method` is NULL): group those under the label `unknown`.

**Output columns**, in this order:

| Column | Meaning |
|---|---|
| `payment_method` | the payment method, or `unknown` when it is NULL |
| `orders` | number of delivered orders paid this way |
| `revenue` | total `amount` of those orders |

Return one row per payment method that has at least one delivered order. Row order doesn't
matter.
