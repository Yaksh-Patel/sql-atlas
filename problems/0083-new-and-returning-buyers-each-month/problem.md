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
  - Then boil the 2025 orders down to one row per customer per month, put each customer's first month next to it, and count the rows whose month is the first month and the rows whose month is later.
  - "date_trunc('month', MIN(ordered_at))::date AS first_month, over all of a customer's orders; then COUNT(*) FILTER (WHERE order_month = first_month) AS new_buyers."
added: 2026-12-10
---

Lantern & Loom's marketing team wants to know, month by month through 2025, how many of its
buyers were **new** to the shop and how many were **coming back**. The orders go back to 2023.

A customer is a **buyer** in a calendar month if they placed at least one order in it, and counts
once that month however many orders they placed. A buyer is **new** in the month of their
first-ever order, taken over all their orders, and **returning** in every later month. The report
covers orders from 00:00 on 1 January 2025 up to, but not including, 00:00 on 1 January 2026.

Count each month's new and returning buyers. For example, a customer who first ordered in
November 2024 and orders twice in January 2025 is one returning buyer in January. A customer
whose first two orders are both in January 2025 is one new buyer there, and not also a
returning one.

| Column | Meaning |
|---|---|
| `order_month` | the first day of the month, as a date, not a timestamp |
| `new_buyers` | new buyers that month; 0 if none |
| `returning_buyers` | returning buyers that month; 0 if none |

One row per month of 2025 with at least one order; a month with no orders has no row. Order by
`order_month`, earliest first.
