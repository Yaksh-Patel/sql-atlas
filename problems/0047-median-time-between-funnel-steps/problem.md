---
id: 47
slug: median-time-between-funnel-steps
title: Median time between funnel steps
difficulty: hard
categories: [funnels, percentiles, ctes]
domain: marketing
ordered: true
hints:
  - Boil each visitor down to one row with three times, the first ad click, the first signup and the first purchase, before comparing anything. Every rule is then a comparison between columns of that row.
  - The signup-to-purchase visitors are the click-to-signup visitors with two more conditions on the purchase. Each transition is then one aggregate with no grouping, which returns a row even when no visitor qualifies, so stacking the two gives exactly two rows.
  - "`ROUND(PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY EXTRACT(EPOCH FROM signed_up_at - clicked_at) / 60)::numeric, 1)`"
added: 2026-12-06
---

Brightfern's acquisition funnel has three steps: a visitor **clicks an ad**, **signs up** for an
account, and makes a **purchase**. The team already knows how many people get through; now they
want the typical time from each step to the next.

In `site_events` the steps are the events `ad_click`, `signup` and `purchase`; other event types
are ignored. Times are recorded to the whole minute.

For each visitor, use only the **first** event of each step: their earliest click (T1), signup
(T2) and purchase (T3). Later repeats never count, even to rescue a visitor whose first events
are out of order.

- A visitor counts for **click to signup** when T2 is at or after T1 and no more than 7 days
  after it (exactly 7 days still counts; a minute more does not). Their gap is T2 minus T1.
- They also count for **signup to purchase** when T3 is at or after T2 and still no more than 7
  days after **T1**. Their gap is T3 minus T2.

A visitor missing a step doesn't count for any transition that needs it. Two steps in the same
minute are in order, with a gap of 0.

For example, a visitor who clicks at 09:00 on 7 May, signs up at 18:00 on 9 May and buys at 08:00
on 15 May counts for click to signup, with a gap of 3,420 minutes, but not for signup to
purchase: the purchase is more than 7 days after the click.

For each transition, report how many visitors count and their **median** gap: the middle gap, or
the mean of the two middle gaps when the count is even.

| Column | Meaning |
|---|---|
| `transition` | `click_to_signup` or `signup_to_purchase` |
| `visitors` | the number of visitors counted for it |
| `median_minutes` | their median gap in minutes, rounded to 1 decimal place; blank (NULL) when `visitors` is 0 |

Always exactly two rows, one per transition, even when nobody counts for one of them. Order by
`transition`, `click_to_signup` first.
