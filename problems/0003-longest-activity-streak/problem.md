---
id: 3
slug: longest-activity-streak
title: Longest daily activity streak
difficulty: hard
categories: [gaps-islands, window-functions, dates, ctes]
domain: product-analytics
ordered: true
hints:
  - Reduce the events to one row per user per active date first. Several events on one date are still one day.
  - Within a run of consecutive dates, each date minus its position in the user's date order gives the same value for every date in the run. Plain date arithmetic keeps working across month and year ends; a day-of-year counter does not.
  - "On the active dates, day - (ROW_NUMBER() OVER (PARTITION BY user_id ORDER BY day))::int gives each streak its own key. Group by user and key, then keep the longest per user, earliest start first on ties."
added: 2026-12-05
---

Fieldnote's growth team wants to know each user's best run of daily use.

A user is **active** on a date if they have at least one event of any type on that UTC calendar
date; the time of day doesn't matter, so 23:59 and 00:00 the next morning fall on different dates.
A **streak** is a run of consecutive calendar dates on which the user was active, and missing
even one date ends it. Streaks carry on across month and year ends: 28 February, 1 March and
2 March in a common year is a 3-day streak, as is 31 December, 1 January and 2 January.

For every user with at least one event, report their **longest** streak. When a user has several
streaks of that same length, report the one that started earliest. For example, a user active on
1, 2, 3, 6 and 7 March has streaks of 3 days (from 1 March) and 2 days (from 6 March), so the
answer is 1 March and 3 days. A user who was never active two days running has a 1-day streak
starting on their first active date.

| Column | Meaning |
|---|---|
| `user_id` | the user |
| `streak_start` | the first date of that streak (a date, not a timestamp) |
| `streak_days` | the number of days in it |

One row per user. Order by `streak_days`, longest first, then by `user_id`, lowest first.
