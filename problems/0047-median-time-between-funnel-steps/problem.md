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
  - A visitor counts for click-to-signup when the signup is at or after the click and at most 7 days after it. They count for signup-to-purchase when, on top of that, the purchase is at or after the signup and still at most 7 days after the click. Each transition is its own aggregate, so two SELECTs joined with UNION ALL give exactly two rows.
  - "ROUND(PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY EXTRACT(EPOCH FROM signed_up_at - clicked_at) / 60)::numeric, 1)"
added: 2026-12-06
---

Brightfern's acquisition funnel has three steps: a visitor **clicks an ad**, **signs up** for an
account, and makes a **purchase**. The team already knows how many people get through. Now they
want to know how long it takes: the typical time from each step to the next.

`site_events` logs what each visitor did. The three steps are the events `ad_click`, `signup` and
`purchase`; other event types (`page_view`, `basket_add`) are not steps and are ignored.
Timestamps are recorded to the whole minute (the seconds are always `:00`).

For each visitor, use only the **first** event of each step: their earliest `ad_click` (call it
T1), earliest `signup` (T2) and earliest `purchase` (T3). Later clicks, repeated signups and
repeat purchases don't matter, and they never rescue a visitor whose first events are in the
wrong order.

- A visitor counts for **click to signup** when they have T1 and T2, T2 is at or after T1, and
  T2 is at most 7 days after T1: `T2 <= T1 + INTERVAL '7 days'`, so exactly 7 days (10,080
  minutes) still counts and one minute more does not. Their gap is T2 − T1.
- A visitor counts for **signup to purchase** when they count for click to signup, they have T3,
  T3 is at or after T2, and T3 is also at most 7 days after **T1** (the window always runs from
  the first click). Their gap is T3 − T2.

So a visitor who never clicked an ad, never signed up, or signed up before their first ad click
is in neither transition. A visitor who signed up in time but never bought, bought too late, or
made their first purchase before signing up (as a guest) counts for click to signup only. Two
steps in the same minute are in order, with a gap of 0.

For each transition, report the **median** gap in minutes. Use the continuous (interpolated)
median: with an even number of visitors it is the mean of the two middle gaps (Postgres's
`PERCENTILE_CONT(0.5)`). Return it as a `numeric` in minutes, rounded with `ROUND(…, 1)`, for
example `47.5` or `1800.0`.

**Output columns**, in this order:

| Column | Meaning |
|---|---|
| `transition` | `click_to_signup` or `signup_to_purchase` (`text`) |
| `visitors` | number of visitors counted for that transition |
| `median_minutes` | median gap in minutes, rounded to 1 decimal; NULL when `visitors` is 0 |

Always return exactly **two rows**, one per transition, even when no visitor counts for one of
them. Order them by `transition` (`click_to_signup` first).
