---
id: 77
slug: features-that-grew-every-month
title: Features that grew every month
difficulty: medium
categories: [lag-lead, having, dates]
domain: product-analytics
ordered: true
hints:
  - "Count distinct users per feature per month first. A month with no uses has no row in that count, but it still has to be compared as 0, so build every feature and month pair for the six months and fill the missing ones with 0."
  - "With one row per feature per month, a window function can fetch the month before, within the same feature. January's previous month is missing (NULL); it has nothing to beat, so don't let it count for or against the feature."
  - "LAG(users) OVER (PARTITION BY feature ORDER BY month) AS prev_users, then keep a feature with HAVING COUNT(*) FILTER (WHERE users <= prev_users) = 0. FILTER doesn't count a NULL comparison, so January drops out on its own."
added: 2026-12-10
---

Fieldnote's product team is reviewing the features it shipped or promoted in the first half of
2025, and wants the ones whose audience grew every single month.

`feature_uses` has one row each time a user used a feature. Look only at uses from 00:00 on
1 January 2025 up to, but not including, 00:00 on 1 July 2025 (UTC); a use belongs to the
calendar month of its `used_at`.

A feature's **monthly users** are the distinct users who used it that month: someone who used it
ten times counts once, and a month with no uses has 0. A feature **grew every month** when
February's monthly users are strictly more than January's, March's strictly more than
February's, and so on up to June over May. January isn't compared with anything before it, so
it can be 0.

For example, a feature with monthly users of 0, 2, 3, 5, 6 and 9 from January to June grew every
month, with 9 June users. One with 4, 5, 0, 6, 7, 8 didn't (nobody in March), and neither did
one with 1, 2, 2, 3, 4, 5 (flat in March).

| Column | Meaning |
|---|---|
| `feature` | a feature that grew every month |
| `june_users` | its monthly users in June 2025 |

One row per feature that grew every month. Order by `june_users`, highest first, then by
`feature` alphabetically.
