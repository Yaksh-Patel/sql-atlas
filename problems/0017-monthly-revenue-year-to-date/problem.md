---
id: 17
slug: monthly-revenue-year-to-date
title: Monthly revenue with a year-to-date total
difficulty: medium
categories: [running-totals, window-functions, dates]
domain: e-commerce
ordered: true
hints:
  - Total delivered revenue per month first. A month with no delivered orders has no row yet, so build the list of months separately (generate_series) and LEFT JOIN the totals onto it.
  - The year-to-date total is a running SUM that starts again each January. The change is this month's revenue minus LAG of it, and LAG must not start again in January.
  - SUM(revenue) OVER (PARTITION BY date_trunc('year', month) ORDER BY month)
added: 2026-12-06
---

Lantern & Loom's finance team wants a monthly revenue report that shows how each year is
building up and how each month compares with the one before.

**Revenue** is the total `amount` of **delivered orders** (`status = 'delivered'`); orders in
any other status don't count. An order belongs to the calendar month of its `ordered_at` (a UTC
timestamp).

Report **every calendar month** from the month of the earliest delivered order to the month of
the latest delivered order, inclusive. A month inside that range with no delivered orders still
appears, with revenue `0`. Months before the first or after the last delivered order don't
appear, even if they have orders in other statuses. If there are no delivered orders at all,
return no rows.

**Output columns**, in this order:

| Column | Meaning |
|---|---|
| `month` | the first day of the month, as a `date` (e.g. `2025-03-01`, not a timestamp) |
| `revenue` | delivered revenue in that month (`0` if none) |
| `ytd_revenue` | year-to-date revenue: this month's revenue plus every earlier month of the same calendar year. It starts again each January. |
| `change_from_prev_month` | `revenue` minus the previous calendar month's `revenue`. January is compared with the December before it. NULL for the first month in the report. |

Amounts are exact to the penny, so no rounding is needed. One row per month, ordered by
`month` ascending.
