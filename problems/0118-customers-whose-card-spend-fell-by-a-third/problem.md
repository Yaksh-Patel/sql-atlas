---
id: 118
slug: customers-whose-card-spend-fell-by-a-third
title: Customers whose card spend fell by a third
difficulty: medium
categories: [dates, aggregation, ctes, nulls]
domain: finance
ordered: false
hints:
  - Find one date first, the start of the month that holds the latest transaction. Every other edge is a whole number of months before it, and that month itself is in neither period.
  - Give each customer one row with two totals, one per period, across all their accounts. Someone with purchases only in the earlier period still needs a recent total, and it has to be 0 rather than blank before you compare.
  - "COALESCE(SUM(t.amount) FILTER (WHERE t.posted_at >= b.this_month - INTERVAL '3 months'), 0) AS recent, next to the matching sum for the three months before; then keep recent * 3 <= earlier * 2 where earlier > 0."
added: 2026-12-22
---

Quillfield Bank's card team wants to call customers who may be moving their spending to another
bank's card: those whose card spend is down by a third or more, three months against the three before.

A **card purchase** is a `debit` with a `merchant_category`, on any type of account. Nothing else
counts, and refunds (`credit`s) don't reduce spend. A customer's spend covers all their accounts.

The data sets the periods. The calendar month of the latest `posted_at` in `transactions`, whatever
kind of row that is, always counts as unfinished and is left out. The **recent** period is the three
calendar months before it, and the **earlier** period the three before those. If the latest row is on
9 September 2025, recent is June to August and earlier is March to May.

A customer's spend has **fallen by a third** when their recent total is no more than two-thirds of
their earlier total, before any rounding: 900.00 then 600.00 qualifies, 900.00 then 600.01 doesn't.
Someone with no recent purchases has a recent total of 0 and qualifies. Someone with no earlier
purchases is left out.

| Column | Meaning |
|---|---|
| `customer_id` | the customer |
| `full_name` | their name |
| `earlier_avg` | average monthly spend in the earlier period, where a month with no purchases counts as 0, rounded to 2 decimal places |
| `recent_avg` | the same for the recent period |
| `change_pct` | recent total minus earlier total, as a percentage of the earlier total, rounded to 1 decimal place (-33.3 for the first example) |

One row per qualifying customer. Row order doesn't matter.
