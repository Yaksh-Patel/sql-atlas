---
id: 20
slug: weekly-cohort-retention
title: Week-1 retention by weekly signup cohort
difficulty: medium
categories: [cohorts, dates, ctes]
domain: product-analytics
ordered: true
hints:
  - Give every user a cohort week, `date_trunc('week', signed_up_at)::date`. Week 1 is then the same seven days for everyone in a cohort.
  - Week 1 runs from `cohort_week + 7` (inclusive) to `cohort_week + 14` (exclusive). Find the users with an event in that range, then attach them to the cohorts with a LEFT JOIN so cohorts with nobody retained keep their row.
  - "COUNT(r.user_id) counts retained users after FROM cohorts c LEFT JOIN retained r ON r.user_id = c.user_id; divide with 100.0 * COUNT(r.user_id) / COUNT(*)."
added: 2026-12-06
---

Fieldnote's growth team tracks whether new users come back in the week after they join.

Group users into **weekly signup cohorts**. A week runs from Monday 00:00 to the end of Sunday
(UTC), and a user's **cohort week** is the Monday that starts the week containing their
`signed_up_at`, as Postgres's `date_trunc('week', signed_up_at)` gives it. Every user in `users`
belongs to exactly one cohort.

A user is **retained in week 1** if they have at least one event of any type in the calendar week
**right after** their cohort week: from 00:00 on Monday `cohort_week + 7 days` up to, but not
including, 00:00 on Monday `cohort_week + 14 days`. Activity during the signup week itself
doesn't count, and neither does anything later than week 1. Week 1 is the same seven days for
everyone in a cohort, however late in the signup week they joined.

**Output columns**, in this order:

| Column | Meaning |
|---|---|
| `cohort_week` | the Monday that starts the cohort's signup week, as a `date` (not a timestamp at midnight) |
| `cohort_size` | number of users who signed up that week |
| `retained_users` | number of those users retained in week 1 (0 if none) |
| `retention_pct` | `ROUND(100.0 * retained_users / cohort_size, 1)`, a `numeric` with one decimal (`66.7`, `0.0`) |

Return one row per cohort week with at least one signup. A cohort in which nobody was retained
still appears, with `retained_users` 0 and `retention_pct` 0.0. Weeks with no signups don't
appear. Order the rows by `cohort_week` ascending (`ORDER BY cohort_week`).
