---
id: 16
slug: daily-active-users-by-platform
title: Daily active users by platform
difficulty: easy
categories: [dates, aggregation, dedup]
domain: product-analytics
ordered: true
hints:
  - Turn each timestamp into its UTC calendar date, and group by that date and the platform.
  - A user with five events in a day is still one active user, so count distinct users, not rows. The week ends at the end of 16 June, so compare timestamps up to, but not including, midnight at the start of 17 June.
  - "occurred_at >= '2024-06-10' AND occurred_at < '2024-06-17', then COUNT(DISTINCT user_id) grouped by occurred_at::date and platform."
added: 2026-12-06
---

Fieldnote's product team wants a daily active users chart for the week of 10 June 2024, split by
client platform.

The week is 10 to 16 June 2024, in UTC: from 00:00 on 10 June up to, but not including, 00:00
on 17 June. A user is **active** on a platform on a date if they have at least one event on that
platform on that UTC date.

Count the active users for each date and platform. A user active on two platforms on the same
date counts once on each. For example, a user with two web events at 08:15 and 08:47 on 10 June
and an iOS event at 22:40 that day adds 1 to web and 1 to iOS for 10 June.

| Column | Meaning |
|---|---|
| `activity_date` | the UTC date (a date, not a timestamp at midnight) |
| `platform` | the platform: `web`, `ios` or `android` |
| `active_users` | number of distinct users active on that platform on that date |

One row per date and platform with at least one active user; no zero rows. Order by
`activity_date`, earliest first, then by `platform`, alphabetically.
