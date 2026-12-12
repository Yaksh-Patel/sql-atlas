---
id: 84
slug: retention-triangle-by-join-month
title: Monthly retention triangle by join month
difficulty: hard
categories: [cohorts, pivoting, dates, ctes]
domain: gaming
ordered: true
hints:
  - Give every player a join month, then label each of their sessions with how many calendar months after the join month it started. Leave out sessions that started before `joined_at`, and count a player once per label however many sessions share it.
  - Count months from the year and the month together, so a December joiner who plays in January is in month 1. Start from `players` so players who never played stay in the cohort size; a filtered count of distinct players per month then makes the four columns, and it is 0, not blank, when nobody matches.
  - "Month k is over when the month after it starts no later than the day after the cut-off: CASE WHEN join_month + interval '2 months' <= last_day + 1 THEN ROUND(100.0 * active_1 / cohort_size, 1) END AS month_1."
added: 2026-12-10
---

Gravelpine Games wants a **retention triangle**: for the players who joined in each calendar
month, the share who played in that month and in each of the three months after it.

`sessions` has one row each time someone opens the game, counted in the month its `started_at`
falls in. **Guest sessions** have a blank (NULL) `player_id`. When a guest makes an account,
their guest sessions are linked to it, so a player can have sessions that started before their
`joined_at`.

- A player's **join month** is the calendar month of their `joined_at`. Every player is in their
  join month's cohort, including players who never played.
- **Month k**, for k from 0 to 3, is the calendar month k months after the join month: joining
  on 31 January and playing on 1 February is month 1.
- A player is **active** in month k when at least one of their sessions started in that month, at
  or after their `joined_at`.
- The **cut-off date** is the date of the latest `started_at` in `sessions`, guest sessions
  included; the data is complete to the end of that day. Month k of a cohort is **observable**
  when its last day is on or before the cut-off date.

For example, if the latest session starts at 08:00 on 31 January 2025, a November 2024 cohort's
month 2 (January) is observable; had it started at 23:59 on 30 January, month 2 would be blank.

| Column | Meaning |
|---|---|
| `join_month` | the first day of the join month, as a date, not a timestamp |
| `cohort_size` | the number of players who joined that month |
| `month_0` | the percentage of the cohort active in month 0, rounded to 1 decimal place; 0 when it is observable and nobody played; blank (NULL) when it is not observable |
| `month_1`, `month_2`, `month_3` | the same for months 1, 2 and 3 |

One row per month in which at least one player joined. Order by `join_month`, earliest first.
