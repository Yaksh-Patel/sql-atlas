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
  - Fill in the months a viewer paid nothing. Pair each viewer with every calendar month from their first paid month to the last month of data, with an MRR of 0 where they paid nothing, so the month before is always one row back. A positive MRR after a 0 is new only in the viewer's first paid month; later it is a reactivation.
  - "With the gaps filled, LAG(mrr, 1, 0) OVER (PARTITION BY viewer_id ORDER BY month) is last month's MRR, and each movement is a filtered sum: COALESCE(SUM(prev_mrr) FILTER (WHERE prev_mrr > 0 AND mrr = 0), 0) AS churned_mrr."
added: 2026-12-10
---

Halcyon Reel's finance team wants a **monthly recurring revenue** (MRR) bridge for every month of
the data: last month's MRR, plus new, expansion and reactivated MRR, minus contraction and churned
MRR, gives this month's.

`payments` holds each subscription's charges in pence. Changing plan, or coming back after
cancelling, starts a new subscription for the same viewer, so work per viewer. A **refund** has a
negative `amount_pence`: leave refunds out entirely, including when finding the last month of
data.

A viewer's **MRR for a calendar month** is the last charge they paid in it, over all their
subscriptions (an upgrade adds a second charge mid-month), or 0 if they paid nothing. Compare it
with their MRR in the calendar month before (December and the next January are consecutive):

| Movement | When | Amount |
|---|---|---|
| new | the viewer's first month with a charge, ever | this month's MRR |
| expansion | above 0 in both months, and higher this month | the increase |
| contraction | above 0 in both months, and lower this month | the decrease |
| churned | above 0 last month, 0 this month | last month's MRR |
| reactivated | 0 last month, above 0 this month, and not the viewer's first month with a charge | this month's MRR |

For example, a viewer charged 1099 on 5 November and 5 December, nothing in January, and 599 on
18 February adds 1099 to November's new MRR, 1099 to January's churned MRR and 599 to February's
reactivated MRR.

| Column | Meaning |
|---|---|
| `month` | the first day of the month, as a date, not a timestamp |
| `new_mrr`, `expansion_mrr`, `contraction_mrr`, `churned_mrr`, `reactivated_mrr` | the month's total for each movement |
| `closing_mrr` | the total MRR of all viewers that month |

One row per month from the earliest charge's month to the latest's, including months in which
nothing happened. Amounts are in pence, never negative, and 0, not blank (NULL), when there are
none. Order by `month`, earliest first.
