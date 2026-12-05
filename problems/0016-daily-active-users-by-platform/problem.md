---
id: 16
slug: daily-active-users-by-platform
title: Daily active users by platform
difficulty: easy
categories: [dates, aggregation, dedup]
domain: product-analytics
ordered: true
hints:
  - Turn each timestamp into its UTC date with `occurred_at::date`, and group by that date and the platform.
  - A user with five events in a day is still one active user. Count distinct users, not rows.
  - For the window, keep `occurred_at >= '2024-06-10'` and `occurred_at < '2024-06-17'`. A `BETWEEN` on the timestamp stops at midnight on 16 June.
added: 2026-12-06
---

Fieldnote's product team wants a daily active user chart for the week of 10 June 2024, split by
client platform.

Using the `events` table, consider events from **10 June 2024 to 16 June 2024 inclusive** (seven
UTC calendar dates; a date is `occurred_at::date`). A user is **active** on a platform on a date
if they have at least one event on that platform on that date. A user active on two platforms on
the same date counts once on each.

**Output columns**, in this order:

| Column | Meaning |
|---|---|
| `activity_date` | the UTC date, as a `date` (not a timestamp at midnight) |
| `platform` | the platform: `web`, `ios` or `android` |
| `active_users` | number of distinct users active on that platform on that date |

Return one row per date and platform with at least one active user. A date and platform with
no events do not appear (no zero rows). Order the rows by `activity_date` ascending, then by
`platform` ascending (`ORDER BY activity_date, platform`).
