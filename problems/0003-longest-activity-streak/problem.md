---
id: 3
slug: longest-activity-streak
title: Longest daily activity streak
difficulty: hard
categories: [gaps-islands, window-functions, dates, ctes]
domain: product-analytics
ordered: true
hints:
  - Reduce the events to one row per user per active date first.
  - Within a run of consecutive dates, the date minus its row number (counted per user, in date order) is the same for every row.
  - Group by that constant to get each streak, then keep the longest per user, breaking ties by the earlier start date.
added: 2026-12-05
---

Fieldnote's growth team wants to know each user's best run of daily use.

A user is **active** on a date if they have at least one event of any type on that UTC calendar
date (`occurred_at::date`). A **streak** is a run of consecutive calendar dates on which the user
was active. Missing even one date ends the streak.

For every user with at least one event, report their **longest** streak: the date it started
and how many days it lasted. If a user has several streaks of that same longest length, report
the **earliest** one.

**Output columns**, in this order:

| Column | Meaning |
|---|---|
| `user_id` | the user |
| `streak_start` | the first date of the user's longest streak (a `date`) |
| `streak_days` | the number of days in that streak |

Order the rows by `streak_days` descending, then by `user_id` ascending.
