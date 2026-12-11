---
id: 38
slug: accounts-over-screen-limit
title: Accounts over their screen limit
difficulty: hard
categories: [running-totals, window-functions, dates]
domain: streaming
ordered: true
hints:
  - Peak concurrency is easier to find from a stream of events than from the plays themselves. Turn every play into two events, +1 when it starts and −1 when it ends.
  - A running total of those events, per account in time order, is the number of plays running just after each event. Decide which event must come first when one play ends at the same second another starts.
  - "`SUM(delta) OVER (PARTITION BY viewer_id ORDER BY at, delta ROWS UNBOUNDED PRECEDING)`: sorting by `delta` puts the −1s before the +1s at equal times. Then take each account's largest total and the earliest time it occurs."
added: 2026-12-06
---

Halcyon Reel's accounts are shared by households, and each plan caps how many plays an account
may have running at once: its `screen_limit` in `plans`. The trust team wants to find the
accounts that went over the cap, how far, and when that first happened.

A play is **running** from `started_at` up to, but not including, its end `seconds_watched`
seconds later. So a play that ends at the exact second another starts doesn't overlap it, and
plays that start at the same second are all running at that second. A play with
`seconds_watched` 0 is never running; one with a blank (NULL) `seconds_watched` has no known end
and is left out entirely.

An account's **peak** is the largest number of its plays running at the same moment. Judge each
account by its current plan in `viewers`. Reaching the limit exactly is allowed.

For example, a `standard` account (limit 2) starts plays at 20:00 for 110 minutes, at 20:30 for
50 minutes and at 21:05 for 45 minutes. All three are running at 21:05, so its peak is 3, first
reached at 21:05, and it is over its limit.

List every account whose peak is above its screen limit.

| Column | Meaning |
|---|---|
| `viewer_id` | the account |
| `plan` | its plan |
| `screen_limit` | that plan's screen limit |
| `peak_streams` | its peak |
| `first_peak_at` | the earliest moment at which that many of its plays were running (a timestamp) |

One row per account over its limit. Order by `viewer_id`, lowest first.
