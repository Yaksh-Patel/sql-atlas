---
id: 18
slug: second-order-within-30-days
title: Second order within 30 days
difficulty: medium
categories: [lag-lead, dates]
domain: e-commerce
ordered: false
hints:
  - Number each customer's counted orders in time order. The second order is number 2, and LAG on that row gives the first.
  - Compare calendar dates, not timestamps. Subtracting one date from another gives a whole number of days.
  - LAG(ordered_at::date) OVER (PARTITION BY customer_id ORDER BY ordered_at, order_id)
added: 2026-12-06
---

Lantern & Loom's retention team wants to know which customers came back quickly: those whose
**second order** was placed **within 30 days** of their **first**.

- **Cancelled orders don't count** (`status = 'cancelled'`): treat them as if they were never
  placed. Every other status counts, including `pending` and `returned`.
- A customer's **first** and **second** orders are their two earliest counted orders by
  `ordered_at`. Two orders placed at exactly the same `ordered_at` are still two separate
  orders: one is the first and the other the second.
- The gap is measured in **calendar days** between the UTC dates of the two orders
  (`ordered_at::date`), ignoring the time of day. An order on 1 March and another on 31 March are
  30 days apart; two orders on the same date are 0 days apart.
- **Within 30 days** means a gap of 30 days or less.

Customers with fewer than two counted orders are left out.

**Output columns**, in this order:

| Column | Meaning |
|---|---|
| `customer_id` | the customer |
| `first_order_date` | the date of their first counted order (a `date`) |
| `second_order_date` | the date of their second counted order (a `date`) |
| `days_between` | the gap in calendar days, as an integer |

Return one row per qualifying customer. Row order doesn't matter.
