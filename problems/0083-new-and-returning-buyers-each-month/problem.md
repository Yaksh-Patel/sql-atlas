---
id: 83
slug: new-and-returning-buyers-each-month
title: New and returning buyers each month
difficulty: easy
categories: [cohorts, aggregation, dates]
domain: e-commerce
ordered: true
hints:
  - Every customer has exactly one first month, the month of their earliest order. Work that out once per customer, from all their orders, before you look at 2025 at all.
  - Then boil the 2025 orders down to one row per customer per month (`DISTINCT` does it), join the first months on, and count the rows whose month is the first month and the rows whose month is later.
  - "date_trunc('month', MIN(ordered_at))::date AS first_month, from orders GROUP BY customer_id with no WHERE; then COUNT(*) FILTER (WHERE order_month = first_month) AS new_buyers."
added: 2026-12-10
---

Lantern & Loom's marketing team wants to know, month by month through **2025**, how many of the
people buying were **new** to the shop and how many were **coming back**.

Every row of `orders` is one order, and every order counts. The data goes back to 2023.

- A customer is a **buyer** in a month if they placed at least one order in that calendar month.
- A buyer is **new** in the month of their **first-ever order**: the calendar month that contains
  their earliest `ordered_at` across **all** their orders, whenever placed. A customer whose first
  order was in November 2024 is not new in January 2025.
- Every other buyer in a month is **returning**: their first order was in an earlier month.
- A buyer counts **once** per month, however many orders they placed in it. A new buyer who
  orders again later in their first month is still just one new buyer that month, not also a
  returning one.

The report covers the twelve months of 2025: orders with `ordered_at` from `2025-01-01 00:00:00`
up to, but not including, `2026-01-01 00:00:00`. A month of 2025 with no orders at all has no row.

**Output columns**, in this order:

| Column | Meaning |
|---|---|
| `order_month` | the first day of the month, as a `date` (`2025-03-01`, not a timestamp) |
| `new_buyers` | the number of new buyers that month (`0` if none) |
| `returning_buyers` | the number of returning buyers that month (`0` if none) |

Return one row per month of 2025 with at least one order, earliest first
(`ORDER BY order_month`).
