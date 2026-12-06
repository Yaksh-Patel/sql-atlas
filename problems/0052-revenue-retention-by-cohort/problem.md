---
id: 52
slug: revenue-retention-by-cohort
title: Revenue retention by first-payment cohort
difficulty: hard
categories: [cohorts, pivoting, dates, ctes]
domain: streaming
ordered: true
hints:
  - Work per viewer first. Leave the refunds out, then each viewer's cohort month is the month of their earliest payment across all their subscriptions. Label every payment with how many calendar months after that cohort month it was taken.
  - Count calendar months from the year and the month, not from days, so that 31 January is month 0 of a January cohort and January is month 1 of a December cohort. Then one GROUP BY cohort_month with a filtered sum per month gives the four revenues.
  - "COALESCE(SUM(amount_pence) FILTER (WHERE month_number = 1), 0) is month-1 revenue; turn it into ROUND(100.0 * rev_1 / rev_0, 1), but only when cohort_month + interval '1 month' is not after the last month with a payment (otherwise NULL)."
added: 2026-12-06
---

Halcyon Reel's finance team wants a **revenue-retention matrix**: of the money a group of new
subscribers paid in their first month, how much is still coming in one, two and three months
later?

Each row in `subscriptions` is one subscription a viewer started, and `payments` holds the
charges taken on it. Amounts are whole pence (`amount_pence` `599` is £5.99), never 0. About the
data:

- A new subscription usually starts with a free trial, so the first charge can come days or
  weeks after `started_at`, sometimes in the next month. A subscription may have no payments at
  all (the viewer cancelled during the trial).
- A viewer who cancels and comes back later, or who changes plan, gets a **new subscription** row
  with the same `viewer_id`. It is still the same subscriber.
- A **refund** is a row with a negative `amount_pence`. This report is about gross takings, so
  leave refunds out entirely: they don't reduce any month's revenue, and they don't count towards
  the last month of data below.

**Definitions**

- A viewer's **cohort month** is the calendar month of their **first payment**, over all their
  subscriptions (not the month a subscription started). Each viewer who has paid at least once is
  in exactly one cohort; a viewer who never paid is in none.
- **Month k** of a cohort is the calendar month k months after the cohort month, for k = 0 to 3.
  Month 0 is the cohort month itself; for a December 2024 cohort, month 1 is January 2025. Months
  are calendar months whatever the day: a payment on 31 January is in January.
- A cohort's **month-k revenue** is the sum of `amount_pence` over every payment its viewers made,
  on any of their subscriptions, in month k. Payments after month 3 are not used.
- The **last month of data** is the calendar month of the latest payment in `payments`.

**Output columns**, in this order:

| Column | Meaning |
|---|---|
| `cohort_month` | the first day of the cohort month, as a `date` (for example `2025-01-01`, not a timestamp) |
| `subscribers` | the number of viewers in the cohort |
| `month_0` | month-0 revenue as a percentage of month-0 revenue: always `100.0` |
| `month_1` | `ROUND(100.0 * month-1 revenue / month-0 revenue, 1)`, a `numeric` with one decimal |
| `month_2` | the same for month 2 |
| `month_3` | the same for month 3 |

For `month_1` to `month_3`:

- If month k is **after** the last month of data, the column is `NULL`: that month hasn't
  happened yet.
- Otherwise it is the percentage, and `0.0` when the cohort's viewers paid nothing that month.
  It can be above `100.0` when viewers moved to a dearer plan.

Return one row per cohort month. A month in which no viewer made their first payment has no row.
Order the rows by cohort month, earliest first (`ORDER BY cohort_month`).
