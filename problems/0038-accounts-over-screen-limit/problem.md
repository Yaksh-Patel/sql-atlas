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
  - A running total of those events, per account in time order, is the number of plays running just after each event. Think about which event must come first when one play ends at the same second another starts.
  - "SUM(delta) OVER (PARTITION BY viewer_id ORDER BY at, delta ROWS UNBOUNDED PRECEDING): sorting by delta puts the −1s before the +1s at equal times. Then take each account's largest total and the earliest time it occurs."
added: 2026-12-06
---

Halcyon Reel's accounts are shared by households, and each plan caps how many plays an account
may have running at once: its **screen limit** in `plans`. The trust team wants to find accounts
that went over the cap, how far, and when that first happened.

A play with a known duration is **running** from `started_at` up to, but not including,
`started_at + seconds_watched` seconds: the half-open interval `[start, end)`. So:

- A play that ends at the exact second another starts does **not** overlap it.
- Plays that start at the same second are all running at that second.
- A play with `seconds_watched` = 0 is never running, and a play with `seconds_watched` NULL has
  no known end, so it is left out entirely.

An account's **peak** is the largest number of its plays running at the same moment. List every
account whose peak is **greater than** its plan's screen limit (reaching the limit exactly is
allowed). Judge each account by its current `viewers.plan`. An account with no plays that are
ever running does not appear.

**Output columns**, in this order:

| Column | Meaning |
|---|---|
| `viewer_id` | the account |
| `plan` | its plan |
| `screen_limit` | that plan's screen limit |
| `peak_streams` | the account's peak: the most of its plays running at one moment (an integer) |
| `first_peak_at` | the earliest moment at which that many plays were running (a `timestamp`) |

Order the rows by `viewer_id` ascending.
