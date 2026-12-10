---
id: 73
slug: orders-beside-first-and-latest
title: Every order beside the customer's first and latest
difficulty: medium
categories: [window-functions, ctes]
domain: e-commerce
ordered: false
hints:
  - Every delivered order in the period stays as its own row, so this is a window function, not a GROUP BY. Then decide which filter has to run before the window (it changes what "first" means) and which has to run after it (it only picks the rows to show).
  - FIRST_VALUE with ORDER BY works as you'd expect. LAST_VALUE with ORDER BY and no frame doesn't, because the default frame ends at the current row. Either give it a frame that reaches the end of the customer's orders, or sort newest first and use FIRST_VALUE again.
  - "LAST_VALUE(amount) OVER (PARTITION BY customer_id ORDER BY ordered_at, order_id ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING), computed over delivered orders only, before keeping the first half of 2025."
added: 2026-12-10
---

Lantern & Loom's customer team is reviewing every **delivered** order placed in the **first half
of 2025**. Next to each one they want two reference points for the same customer: the amount of
their **first** delivered order and the amount of their **latest** delivered order, so they can
see whether a customer is spending more or less than when they started, and where they are now.

- Only orders with `status = 'delivered'` count, both as rows of the report and as a customer's
  first or latest order. Orders in any other status (`pending`, `shipped`, `cancelled`,
  `returned`) are ignored entirely.
- The report has a row for each delivered order with `ordered_at` from **2025-01-01 00:00:00 up
  to, but not including, 2025-07-01 00:00:00**.
- A customer's first and latest delivered orders are taken over **all** their delivered orders,
  **whenever they were placed**: the first may be from 2023 or 2024, and the latest may be from
  after June 2025. An order in the period can itself be the first or the latest.
- Orders are put in time order by `ordered_at`. When two of a customer's delivered orders have
  exactly the same `ordered_at`, the one with the **lower `order_id`** counts as earlier. Order
  ids don't otherwise follow time: an order imported late can have a lower id than an earlier one.

**Output columns**, in this order:

| Column | Meaning |
|---|---|
| `order_id` | the delivered order in the period |
| `customer_id` | its customer |
| `ordered_at` | when it was placed, the `timestamp` as stored |
| `amount` | its amount |
| `first_amount` | the amount of the customer's first delivered order |
| `latest_amount` | the amount of the customer's latest delivered order |
| `change_from_first` | `amount − first_amount` (negative when this order is smaller; `0` for the first order itself) |

Amounts are exact, so no rounding is needed. Return **one row per delivered order in the
period**; customers with no delivered order in the period don't appear. Row order doesn't matter.
