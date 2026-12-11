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
  - Count calendar months from the year and the month, not from days, so that 31 January is month 0 of a January cohort and January is month 1 of a December cohort. Then group by cohort with one filtered sum per month, and compare each month with the last month of data to decide between a number and a blank.
  - "`COALESCE(SUM(amount_pence) FILTER (WHERE month_number = 1), 0)` is month-1 revenue; turn it into `ROUND(100.0 * rev_1 / rev_0, 1)` only when `cohort_month + interval '1 month' <= last_month`."
added: 2026-12-06
---

Halcyon Reel's finance team wants a **revenue-retention matrix**: of the money a group of new
subscribers paid in their first month, how much is still coming in one, two and three months
later?

Each row of `subscriptions` is one subscription a viewer started, and `payments` holds the
charges taken on it, in whole pence (`599` is £5.99; never 0).

- A free trial means the first charge can come weeks after `started_at`, even in a later month,
  and some subscriptions are never charged at all.
- A viewer who comes back or changes plan gets a new subscription with the same `viewer_id`. It
  is still the same subscriber.
- A **refund** has a negative `amount_pence`. This report is about gross takings, so leave
  refunds out of everything.

A viewer's **cohort month** is the calendar month of their first payment, over all their
subscriptions; a viewer who never paid is in no cohort. **Month k** of a cohort is the calendar
month k months later: month 0 is the cohort month itself, and January is month 1 of a December
cohort. The day doesn't matter, so a payment on 31 January is in January. A cohort's
**month-k revenue** is everything its viewers paid in month k, on any subscription. The **last
month of data** is the month of the latest payment.

For example, if a January cohort paid 2797 pence in January and 1698 in February, its `month_1`
is 60.7. If the latest payment is in April, the January cohort's `month_3` (April) is a number,
but the February cohort's `month_3` (May) is blank.

Build the matrix for months 0 to 3.

| Column | Meaning |
|---|---|
| `cohort_month` | the first day of the cohort month, a date (not a timestamp) |
| `subscribers` | the number of viewers in the cohort |
| `month_0` | month-0 revenue as a percentage of itself: always 100.0 |
| `month_1` | month-1 revenue as a percentage of month-0 revenue, rounded to 1 decimal place |
| `month_2` | the same for month 2 |
| `month_3` | the same for month 3 |

`month_1` to `month_3` are blank (NULL) when that month is after the last month of data, and
0.0 when it isn't but the cohort paid nothing in it. They can pass 100.0 when viewers move to a
dearer plan.

One row per cohort month. Order by `cohort_month`, earliest first.
