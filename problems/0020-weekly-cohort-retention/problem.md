---
id: 20
slug: weekly-cohort-retention
title: Week-1 retention by weekly signup cohort
difficulty: medium
categories: [cohorts, dates, ctes]
domain: product-analytics
ordered: true
hints:
  - Give every user a cohort week, the Monday that starts their signup week. Week 1 is then the same seven days for everyone in a cohort, so measure it from the cohort week, not from each user's signup time, and compare dates rather than week numbers (they restart in January).
  - Find the users with any event from 7 days after the cohort week (included) to 14 days after it (not included). Then attach them to every cohort user, keeping users who weren't retained, so cohorts with nobody retained keep their row.
  - "date_trunc('week', signed_up_at)::date AS cohort_week; retained when occurred_at >= cohort_week + 7 AND occurred_at < cohort_week + 14; ROUND(100.0 * COUNT(r.user_id) / COUNT(*), 1)."
added: 2026-12-06
---

Fieldnote's growth team tracks whether new users come back in the week after they join.

Weeks run from Monday 00:00 to the end of Sunday (UTC). A user's **cohort week** is the Monday
that starts the week containing their `signed_up_at`; every user in `users` belongs to exactly
one cohort. A user is **retained** if they have at least one event of any type in **week 1**:
the whole calendar week right after the cohort week, from 00:00 on that next Monday up to, but
not including, 00:00 on the Monday after. Activity in the signup week, or later than week 1,
doesn't count.

For example, the cohort of Monday 1 January 2024 has week 1 from 8 to 14 January. A user who
signed up at 22:30 on Sunday 7 January and opened the app at 08:00 on 8 January is retained; one
who signed up on 3 January and was active only on 4 and 5 January is not.

| Column | Meaning |
|---|---|
| `cohort_week` | the Monday that starts the signup week (a date, not a timestamp at midnight) |
| `cohort_size` | users who signed up that week |
| `retained_users` | those of them retained in week 1; 0 if none |
| `retention_pct` | retained users as a percentage of the cohort, rounded to 1 decimal place (2 of 3 is 66.7) |

One row per week with at least one signup, including cohorts where nobody was retained (0 and
0.0). Order by `cohort_week`, earliest first.
