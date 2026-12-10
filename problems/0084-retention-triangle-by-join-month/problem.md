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
  - Count months from the year and the month together, so a December joiner who plays in January is in month 1. Start from `players` and LEFT JOIN the activity, so players who never played stay in the cohort size; then one GROUP BY with a filtered `COUNT(DISTINCT player_id)` per month makes the four columns.
  - "Month k is over by the cut-off date when join_month + (k + 1) months <= cut-off date + 1 day: CASE WHEN join_month + interval '2 months' <= last_day + 1 THEN ROUND(100.0 * active_1 / cohort_size, 1) END is month_1."
added: 2026-12-10
---

Gravelpine Games wants a **retention triangle**: for the players who joined in each calendar
month, what share of them played in that month, and in each of the three months after it?

`players` has one row per account, with the moment it was made in `joined_at`. `sessions` has one
row each time someone opens the game. About the sessions:

- A session belongs to the month in which it **started**; one that runs past midnight into the
  next month still counts in the month of `started_at`.
- A player can have any number of sessions in a month. `session_id` values are not in time order.
- **Guest sessions**, played without signing in, have a NULL `player_id`. When a guest later makes
  an account, their earlier guest sessions on that device are linked to the new `player_id`, so a
  player can have sessions that **started before their `joined_at`**. Those sessions don't count
  as activity at all, even when they are in the join month.

**Definitions**

- A player's **join month** is the calendar month of their `joined_at`. Every player is in exactly
  one cohort, including players who have never played.
- **Month k** of a cohort, for k = 0 to 3, is the calendar month k months after the join month.
  Month 0 is the join month itself; for a November 2024 cohort, month 2 is January 2025. Days
  don't matter: a player who joined on 31 January and played on 1 February was active in month 1.
- A player is **active in month k** if they have at least one session that started in that
  calendar month and at or after their `joined_at`.
- The **cut-off date** is the date of the latest `started_at` in `sessions` (every row, guest
  sessions included). The data is complete up to the end of that day.
- Month k of a cohort is **observable** when it is over by the cut-off date: its last day is on or
  before the cut-off date. If the latest session started at `2025-03-31 08:00`, March 2025 is
  observable; if it started at `2025-03-30 23:59`, March is not (a month only partly seen would
  understate retention). Never use today's date: the data is a snapshot.

**Output columns**, in this order:

| Column | Meaning |
|---|---|
| `join_month` | the first day of the join month, as a `date` (`2024-11-01`, not a timestamp) |
| `cohort_size` | the number of players who joined that month |
| `month_0` | `ROUND(100.0 * players active in month 0 / cohort_size, 1)`, a `numeric` with one decimal |
| `month_1` | the same for month 1 |
| `month_2` | the same for month 2 |
| `month_3` | the same for month 3 |

Each `month_k` column is `NULL` when month k of that cohort is not observable. When it is
observable it is the percentage, and `0.0` when nobody in the cohort was active that month. So
the newest cohorts fill a triangle of NULLs, and a cohort whose join month is not over yet has
all four columns NULL.

Return one row per month in which at least one player joined; months with no new players have
no row. Order the rows by join month, earliest first (`ORDER BY join_month`).
