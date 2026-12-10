---
id: 107
slug: monthly-recurring-revenue-movements
title: Monthly recurring revenue movements
difficulty: hard
categories: [cohorts, window-functions, dates, ctes]
domain: streaming
ordered: true
hints:
  - Work per viewer, not per subscription. Leave the refunds out and give each viewer one MRR per calendar month, the last charge they paid in it. Then compare each month with the calendar month before it, which is not always the viewer's previous paid month.
  - Fill in the months a viewer paid nothing. Cross each viewer with every calendar month from their first paid month to the last month of data (`generate_series`), with an MRR of 0 where they paid nothing, so the month before is always one row back. A positive MRR after a 0 is new only in the viewer's first paid month; later it is a reactivation.
  - "With the gaps filled, LAG(mrr, 1, 0) OVER (PARTITION BY viewer_id ORDER BY month) is last month's MRR, and each movement is a filtered sum: COALESCE(SUM(prev_mrr) FILTER (WHERE prev_mrr > 0 AND mrr = 0), 0) AS churned_mrr."
added: 2026-12-10
---

Halcyon Reel's finance team reports **monthly recurring revenue** (MRR) as a bridge: last month's
MRR, plus what new subscribers brought, plus upgrades, minus downgrades, minus subscribers who
left, plus subscribers who came back, gives this month's MRR. They want the bridge for every
month of the data.

Each row in `subscriptions` is one subscription a viewer started, and `payments` holds the
charges taken on it. Amounts are whole pence (`599` is £5.99). About the data:

- A viewer's first subscription usually starts with a free trial, so the first charge can come
  weeks after `started_at`, even in the next month. A subscription cancelled during its trial
  has no payments.
- Renewals are charged on the same day each month (the month's last day when it is shorter).
- **Changing plan** starts a new subscription for the same viewer. An upgrade is charged at once,
  so that month can have two charges: the old plan's renewal and then the new plan's first
  charge. A downgrade starts at the next renewal.
- A viewer who cancels and comes back later also gets a new subscription, charged at once.
- A **refund** is a row with a negative `amount_pence`. Leave refunds out entirely: they don't
  change anyone's MRR, and they don't count when finding the last month of data.

**Definitions** (a month is always a calendar month)

- A viewer's **MRR for a month** is the amount of the **last charge** they paid that month, over
  all their subscriptions (a viewer's charges never share a `paid_at`). If they paid nothing that
  month, their MRR is 0.
- Compare each viewer's MRR in a month with their MRR in the **calendar month before** it:

| Movement | When | Amount |
|---|---|---|
| new | MRR above 0 in the viewer's first month with a charge, ever | this month's MRR |
| expansion | above 0 in both months, and higher this month | the increase |
| contraction | above 0 in both months, and lower this month | the decrease |
| churned | above 0 last month, 0 this month | last month's MRR |
| reactivated | 0 last month, above 0 this month, and the viewer has paid in some earlier month | this month's MRR |

- So a subscriber whose last payment is in March **churns in April**, and one who pays again
  after a gap of any length is **reactivated**, not new. A viewer who cancels and comes back
  within the same month never left. December and January of the next year are consecutive.
- The **last month of data** is the month of the latest charge. Report every month from the
  month of the earliest charge to the last month of data, both included, including any month in
  which nothing happened. A subscriber who stopped in the last month of data churns in a month
  that isn't reported.

For example, a viewer paying £10.99 on 5 November and 5 December, nothing in January, and £5.99
on 18 February adds 1099 to November's new MRR, 1099 to January's churned MRR, and 599 to
February's reactivated MRR.

**Output columns**, in this order, every amount an integer number of pence:

| Column | Meaning |
|---|---|
| `month` | the first day of the month, as a `date` (`2025-01-01`, not a timestamp) |
| `new_mrr` | the total of that month's new amounts |
| `expansion_mrr` | the total increase |
| `contraction_mrr` | the total decrease, as a positive number |
| `churned_mrr` | the total MRR lost to churn, as a positive number |
| `reactivated_mrr` | the total MRR of reactivated viewers |
| `closing_mrr` | the total MRR of all viewers that month |

A movement with nothing in it is `0`, never NULL. Each month's `closing_mrr` is the month
before's `closing_mrr` + `new_mrr` + `expansion_mrr` + `reactivated_mrr` − `contraction_mrr` −
`churned_mrr`. Order the rows by `month`, earliest first (`ORDER BY month`).
