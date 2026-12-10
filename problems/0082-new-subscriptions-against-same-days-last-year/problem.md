---
id: 82
slug: new-subscriptions-against-same-days-last-year
title: New subscriptions year to date against the same days last year
difficulty: hard
categories: [dates, ctes, aggregation, nulls]
domain: streaming
ordered: true
hints:
  - "Work out the cut-off once, from the data, then turn each window into a half-open range: from 1 January up to (but not including) midnight at the end of its last day. That way every subscription on the last day counts, whatever its time."
  - Last year's last day is the cut-off minus one year. Postgres already does the right thing for a leap day (2024-02-29 minus a year is 2023-02-28). Take the year off the cut-off date first and add the day after; doing it the other way round moves the boundary in leap years.
  - "Start FROM plans so every tier gets a row, LEFT JOIN subscriptions, and count each window with COUNT(s.subscription_id) FILTER (WHERE s.started_at >= this_from AND s.started_at < this_to). Growth is ROUND(100.0 * (this_year_subs - last_year_subs) / NULLIF(last_year_subs, 0), 1)."
added: 2026-12-10
---

Halcyon Reel's growth team checks new subscriptions part-way through the year. Comparing the
year so far with the whole of last year would always look bad (last year had more days in it),
so they compare **this year to date** with **the same days last year**, tier by tier.

Each row of `subscriptions` is one new subscription. A viewer who starts, cancels and comes back,
or who switches plan, gets a new row each time, and every row counts: count subscriptions, not
viewers. A subscription's tier is its `plan`. Timestamps are UTC.

**The two windows**

- The **cut-off** is the calendar date of the latest `started_at` in `subscriptions`. The data
  is a snapshot, so the report must come from the data alone, never from today's date. There is
  always at least one subscription.
- **This year to date** runs from 1 January of the cut-off's year through the cut-off date. The
  whole cut-off day counts, any time up to `23:59:59`.
- **The same days last year** run from 1 January of the year before through the date with the
  **same month and day** as the cut-off, again the whole of that day.
- **Leap days.** If the cut-off is 29 February, the year before has no 29 February, so last
  year's window ends on **28 February** (the whole of February). If the year before was the leap
  year, its 29 February is inside the window only when the cut-off is in March or later. For
  example, a cut-off of 28 February 2025 compares 1 Jan–28 Feb 2025 with 1 Jan–28 Feb 2024,
  while a cut-off of 1 March 2025 compares with 1 Jan–1 Mar 2024, 29 February included.
- Subscriptions outside both windows (older years, or later in last year than its last day)
  don't count anywhere.

**Output columns**, in this order:

| Column | Meaning |
|---|---|
| `plan` | the tier, one row for **every** plan in `plans`, even one with no subscriptions in either window |
| `last_year_subs` | subscriptions in that tier in the same days last year (`0` if none) |
| `this_year_subs` | subscriptions in that tier this year to date (`0` if none) |
| `growth_pct` | `ROUND(100.0 * (this_year_subs - last_year_subs) / last_year_subs, 1)`, a `numeric` with one decimal; `-100.0` when there were some last year and none this year; **`NULL`** when `last_year_subs` is `0` (growth from nothing can't be measured) |

Order the rows by tier, the plan with the fewest screens first:
`ORDER BY screen_limit, plan` (from `plans`; `screen_limit` is not an output column).
