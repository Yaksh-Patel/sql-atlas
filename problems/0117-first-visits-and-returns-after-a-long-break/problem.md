---
id: 117
slug: first-visits-and-returns-after-a-long-break
title: First visits and returns after a long break
difficulty: medium
categories: [lag-lead, dates, cohorts, pivoting]
domain: healthcare
ordered: true
hints:
  - Every visit day belongs to exactly one of the three groups, and one fact decides which, the patient's visit day before it. Get the data to one row per patient per day before you look for that fact.
  - The previous visit day can be long before the report starts. If you keep only the report's twelve weeks first, old patients look brand new. Find the previous day over the whole history, then keep the twelve weeks.
  - "visit_day - LAG(visit_day) OVER (PARTITION BY patient_id ORDER BY visit_day) AS days_since, over one row per patient per day; it is NULL for a first visit. Then COUNT(*) FILTER (WHERE days_since >= 180) and its two siblings, per week."
added: 2026-12-22
---

Willowbank Health's front desks give extra time to new patients, and to patients away so long that
their details need checking again. The operations team wants a weekly count of each.

Only `completed` appointments are visits. A **visit day** is a date on which a patient has at least
one visit, by the date of `scheduled_at`; several visits on one date are one visit day.
Appointment ids don't follow time order.

Each visit day falls in one group:

- **first**: the patient has no earlier visit day anywhere in the data;
- **return**: their previous visit day was 180 or more calendar days earlier;
- **regular**: their previous visit day was less than 180 days earlier.

For example, a patient seen on 10 July 2024, 6 January 2025 and 9 January 2025 has a first visit
day, then a return (180 days later), then a regular one.

Count the visit days in each group for the twelve weeks from Monday 6 January to Sunday
30 March 2025, both dates included. Weeks run Monday to Sunday, and the data runs from well before
to after them.

| Column | Meaning |
|---|---|
| `week_start` | the week's Monday, as a date, not a timestamp |
| `first_visits` | visit days in the first group; 0 if none |
| `returns` | visit days in the return group; 0 if none |
| `regular_visits` | visit days in the regular group; 0 if none |

One row per week with at least one visit day; a patient seen on two dates in a week counts twice.
Order by `week_start`, earliest first.
