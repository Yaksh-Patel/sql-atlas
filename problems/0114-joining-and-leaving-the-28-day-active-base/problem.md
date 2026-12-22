---
id: 114
slug: joining-and-leaving-the-28-day-active-base
title: Joining and leaving the 28-day active base
difficulty: hard
categories: [gaps-islands, dates, ctes, window-functions]
domain: product-analytics
ordered: true
hints:
  - Reduce the events to one row per user and active date. Then think in stays rather than days. A user's stay in the base starts on one date and ends on another, and a user can have several stays.
  - Two active dates belong to the same stay when they are at most 28 days apart. The stay's first date is the day the user joins, and 28 days after its last active date is the day they leave. Find the stays from all the history first, then match them to a calendar of the 31 days of May, so days with no change keep their row.
  - "A stay starts where active_on - LAG(active_on) OVER (PARTITION BY user_id ORDER BY active_on) is NULL or more than 28. Number the stays with a running count of those starts; each one then has MIN(active_on) AS joined_on and MAX(active_on) + 28 AS left_on."
added: 2026-12-22
---

Fieldnote's growth team watches its **active base**: the users who have used the app recently. The
total can stay flat while many people come and go, so they want each day's total together with who
joined and who left.

`events` has one row per tracked event, and any event makes its user **active** on its date. All
dates are UTC. The log goes back further than the report and can run past it.

- A user is **in the base** on a day when they were active on at least one of the 28 dates ending
  with that day: the day itself and the 27 before it.
- A user **joins** on a day when they are in the base that day but were not the day before,
  whether they are new or coming back.
- A user **leaves** on a day when they are not in the base that day but were the day before.

For example, a user whose latest event is on 10 April is in the base up to and including 7 May,
and leaves on 8 May. If they are next active on 9 May, they leave on 8 May and join again on 9
May. If they are next active on 8 May, they never left.

Report every day of **May 2025**, from the 1st to the 31st.

| Column | Meaning |
|---|---|
| `day` | the day, as a date, not a timestamp |
| `active_base` | the number of users in the base that day |
| `joined_base` | the number of users who joined that day |
| `left_base` | the number of users who left that day |

One row for each of the 31 days, including days when nothing happened. The counts are 0, not blank
(NULL), when there is nobody to count. Order by `day`, earliest first.
