---
id: 77
slug: features-that-grew-every-month
title: Features that grew every month
difficulty: medium
categories: [lag-lead, having, dates]
domain: product-analytics
ordered: true
hints:
  - Count distinct users per feature per month first. A month with no uses has no row in that count, but it still has to be compared as 0, so build every feature × month pair for the six months and fill the missing ones with 0.
  - With one row per feature per month, LAG(users) OVER (PARTITION BY feature ORDER BY month) gives the month before. January's LAG is NULL; it has nothing to beat, so don't let it count for or against the feature.
  - "Keep a feature when no month fails: HAVING COUNT(*) FILTER (WHERE users <= prev_users) = 0. A NULL comparison is not counted by FILTER, so January drops out on its own."
added: 2026-12-10
---

Fieldnote's product team is reviewing the features it shipped or promoted in the first half of
2025, and wants the ones whose audience **grew every single month**.

`feature_uses` has one row each time a user used a feature (`feature` is a lower snake case name
such as `backlinks` or `voice_memo`). `used_at` is a UTC `timestamp`.

Look only at **January to June 2025**: uses from `2025-01-01 00:00:00` up to and including the
last second of 30 June 2025. A use belongs to the calendar month of its `used_at`. For each
feature and month, the **monthly users** are the number of **distinct users** who used the feature
that month (a user who used it ten times in a month counts once). A month in which nobody used
the feature has **0** monthly users.

A feature **grew every month** when its monthly users in February are strictly greater than in
January, March strictly greater than February, and so on up to June over May: five comparisons,
all strictly greater. So:

- January is the first month of the window and isn't compared with anything before it. It can be
  0: a feature first used in February that then grew every month qualifies (0 in January, more in
  February).
- A month equal to the month before is not growth.
- A month with no uses counts as 0, so a gap in the middle (or nobody in June) breaks the growth.

Uses before 2025 or after June 2025 don't count for anything.

**Output columns**, in this order:

| Column | Meaning |
|---|---|
| `feature` | a feature that grew every month |
| `june_users` | its monthly users in June 2025 (an integer) |

Return one row per feature that grew every month. Order the rows by `june_users` descending,
then by `feature` ascending (`ORDER BY june_users DESC, feature`).
