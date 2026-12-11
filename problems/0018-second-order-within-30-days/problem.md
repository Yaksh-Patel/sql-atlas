---
id: 18
slug: second-order-within-30-days
title: Second order within 30 days
difficulty: medium
categories: [lag-lead, dates]
domain: e-commerce
ordered: false
hints:
  - Drop cancelled orders, then number each customer's remaining orders in time order, breaking a tie on the same moment by `order_id`. Only order 2, and the order just before it for the same customer, matter.
  - Compare calendar dates, not timestamps or whole 24-hour periods. Subtracting one date from another gives a whole number of days.
  - LAG(ordered_at::date) OVER (PARTITION BY customer_id ORDER BY ordered_at, order_id), kept on the row where ROW_NUMBER() over the same window is 2.
added: 2026-12-06
---

Lantern & Loom's retention team wants to know which customers came back quickly: those whose
**second order** was placed **within 30 days** of their **first**.

Cancelled orders (`status` is `cancelled`) don't count: treat them as never placed. Every other
status counts, including `pending` and `returned`. A customer's first and second orders are
their two earliest counted orders by `ordered_at`; two orders at exactly the same moment are
still two orders, one first and one second.

The gap is the number of calendar days between the UTC dates of the two orders, ignoring the
time of day, and **within 30 days** means a gap of 30 or less. For example, 09:00 on 1 March to
18:00 on 31 March is 30 days and qualifies; 23:30 one night to 00:15 the next morning is 1 day;
two orders on the same date are 0 days apart. Only the first two orders matter, so a quick third
order doesn't qualify anyone.

| Column | Meaning |
|---|---|
| `customer_id` | the customer |
| `first_order_date` | the date of their first counted order (a date, not a timestamp) |
| `second_order_date` | the date of their second counted order (a date) |
| `days_between` | the gap in calendar days, as a whole number |

One row per qualifying customer; customers with fewer than two counted orders are left out. Row
order doesn't matter.
