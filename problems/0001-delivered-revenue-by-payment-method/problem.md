---
id: 1
slug: delivered-revenue-by-payment-method
title: Delivered revenue by payment method
difficulty: easy
categories: [filtering, aggregation, nulls]
domain: e-commerce
ordered: false
hints:
  - Only orders whose status is exactly `delivered` count. Pending, shipped and returned orders were never delivered, so leaving out just the cancelled ones isn't enough.
  - "Give a missing payment method its `unknown` label so all of them land in one group. Then count rows, not payment methods: counting the `payment_method` column skips NULLs, so the `unknown` group would show 0."
  - "COALESCE(payment_method, 'unknown') labels the missing ones, and COUNT(*) counts every order in the group."
added: 2026-12-05
---

The finance team wants to know how customers pay for the orders that actually reached them.

In `orders`, only orders with status `delivered` count. Some orders have no payment method
recorded (`payment_method` is NULL); those are reported under the label `unknown`.

For each payment method, find how many delivered orders used it and their total `amount`. For
example, two delivered orders with no payment method, of 10.00 and 15.50, give one row:
`unknown`, 2 orders, revenue 25.50.

| Column | Meaning |
|---|---|
| `payment_method` | the payment method, or `unknown` when it is NULL |
| `orders` | number of delivered orders paid this way (orders, not customers) |
| `revenue` | total `amount` of those orders |

One row per payment method with at least one delivered order; no delivered orders means no rows.
Row order doesn't matter.
