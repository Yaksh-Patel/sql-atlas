---
id: 82
slug: new-subscriptions-against-same-days-last-year
title: New subscriptions year to date against the same days last year
difficulty: hard
categories: [dates, ctes, aggregation, nulls]
domain: streaming
ordered: true
hints:
  - Work out the cut-off once, as a date, from the data. Each window is then a pair of bounds, its first day and the midnight after its last day, so every time on the last day falls inside.
  - Start from `plans` so a tier with nothing in a window still gets a row, and count the two windows separately. For last year's end, take a year off the cut-off date first and then add a day. Postgres turns 29 February minus a year into 28 February; the other order lets a leap day in.
  - "COUNT(s.subscription_id) FILTER (WHERE s.started_at >= this_from AND s.started_at < this_to), with last year's end as (cut_day - interval '1 year')::date + 1."
added: 2026-12-10
---

Halcyon Reel's growth team checks new subscriptions part-way through the year. Comparing the
year so far with all of last year would always look bad, so they compare **this year to date**
with **the same days last year**, tier by tier.

Each row of `subscriptions` is one new subscription, and every row counts: a viewer who comes
back or switches plan has several. A subscription's tier is its `plan`. Times are UTC.

The **cut-off** is the calendar date of the latest `started_at` in the data, never today's date
(there is always at least one subscription). The two windows:

- **This year to date**: from 00:00 on 1 January of the cut-off's year up to, but not including,
  00:00 on the day after the cut-off.
- **The same days last year**: from 00:00 on 1 January of the year before up to, but not
  including, 00:00 on the day after last year's matching date. That date has the cut-off's month
  and day, or is 28 February when the cut-off is 29 February.

A subscription outside both windows counts nowhere. For example, a cut-off of 28 February 2025
compares 1 January to 28 February 2025 with 1 January to 28 February 2024, so 29 February 2024 is
left out; a cut-off of 1 March 2025 runs last year to the end of 1 March 2024, 29 February
included.

Count each tier's subscriptions in both windows and the growth between them.

| Column | Meaning |
|---|---|
| `plan` | the tier: one row for every plan in `plans`, even one with nothing in either window |
| `last_year_subs` | its subscriptions in the same days last year; 0 if none |
| `this_year_subs` | its subscriptions this year to date; 0 if none |
| `growth_pct` | the change from last year to this year as a percentage of last year, rounded to 1 decimal place (3 to 4 is 33.3; some to none is -100.0); blank (NULL) when `last_year_subs` is 0 |

One row per plan. Order by the plan's `screen_limit` in `plans`, fewest screens first, then by
`plan` (`screen_limit` is not an output column).
