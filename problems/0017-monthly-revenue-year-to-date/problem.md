---
id: 17
slug: monthly-revenue-year-to-date
title: Monthly revenue with a year-to-date total
difficulty: medium
categories: [running-totals, window-functions, dates]
domain: e-commerce
ordered: true
hints:
  - Total the delivered revenue per month first. A month with no delivered orders has no row yet, so build the list of months separately, from the first delivered month to the last, and attach the totals to it.
  - "The year-to-date total is a running total that starts again each January. The change from the previous month must not start again: January is compared with December."
  - "SUM(revenue) OVER (PARTITION BY date_trunc('year', month) ORDER BY month) for the year to date, and revenue - LAG(revenue) OVER (ORDER BY month) for the change."
added: 2026-12-06
---

Lantern & Loom's finance team wants a monthly revenue report that shows how each year is building
up and how each month compares with the one before.

**Revenue** is the total `amount` of orders with status `delivered`; other statuses don't count.
An order belongs to the calendar month of its `ordered_at` (UTC). The report covers **every
calendar month** from the month of the earliest delivered order to the month of the latest one,
both included. A month in that range with no delivered orders still appears, with revenue 0;
orders in other statuses never add months. With no delivered orders at all, there are no rows.

For example, if December 2024 brought in 556.00, January 2025 brought in 92.20 and February
nothing, January's row is 92.20, year to date 92.20, change -463.80, and February's is 0, 92.20,
-92.20.

| Column | Meaning |
|---|---|
| `month` | the first day of the month (a date, not a timestamp: `2025-03-01`) |
| `revenue` | delivered revenue that month; 0 if none |
| `ytd_revenue` | this month's revenue plus every earlier month of the same calendar year |
| `change_from_prev_month` | this month's revenue minus the previous calendar month's; blank (NULL) for the first month in the report |

Amounts are exact to the penny, so nothing is rounded. One row per month. Order by `month`,
earliest first.
