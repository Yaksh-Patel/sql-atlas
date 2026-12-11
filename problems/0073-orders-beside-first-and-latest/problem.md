---
id: 73
slug: orders-beside-first-and-latest
title: Every order beside the customer's first and latest
difficulty: medium
categories: [window-functions, ctes]
domain: e-commerce
ordered: false
hints:
  - "Every delivered order in the period stays as its own row, so this is a window function, not a grouping. Then decide which filter has to run before the window (it changes what 'first' means) and which has to run after it (it only picks the rows to show)."
  - "Taking the first value of a window sorted in time works as you'd expect. Taking the last value doesn't, because by default a sorted window ends at the current row. Either widen the window to all of the customer's orders, or sort newest first and take the first value again."
  - "LAST_VALUE(amount) OVER (PARTITION BY customer_id ORDER BY ordered_at, order_id ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING), computed over delivered orders only, before keeping the first half of 2025."
added: 2026-12-10
---

Lantern & Loom's customer team is reviewing every delivered order placed in the first half of
2025. Next to each one they want the amounts of the same customer's first and latest delivered
orders, to see whether the customer is spending more or less than when they started.

Only orders whose `status` is `delivered` count, both as rows of the report and as a customer's
first or latest order; other orders are ignored entirely. The report has a row for each delivered
order from 00:00 on 1 January 2025 up to, but not including, 00:00 on 1 July 2025. A customer's
first and latest delivered orders are taken over all their delivered orders, whenever placed.
Orders go in time order by `ordered_at`; two of a customer's orders at exactly the same moment go
by `order_id`, lowest first. Otherwise ids don't follow time.

For example, a customer with delivered orders of 40.00 in November 2024, 25.00 in February 2025
and 70.00 in September 2025, and a cancelled order in December 2024, gets one row: the February
order, with first amount 40.00, latest amount 70.00 and a change of -15.00.

| Column | Meaning |
|---|---|
| `order_id` | the delivered order in the period |
| `customer_id` | its customer |
| `ordered_at` | when it was placed, as stored |
| `amount` | its amount |
| `first_amount` | the amount of the customer's first delivered order |
| `latest_amount` | the amount of the customer's latest delivered order |
| `change_from_first` | `amount` minus `first_amount`: negative when this order is smaller, 0 for the first order itself |

One row per delivered order in the period. Row order doesn't matter.
