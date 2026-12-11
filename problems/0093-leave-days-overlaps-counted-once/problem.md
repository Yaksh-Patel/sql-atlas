---
id: 93
slug: leave-days-overlaps-counted-once
title: Days on leave in 2025, overlaps counted once
difficulty: hard
categories: [gaps-islands, window-functions, dates]
domain: hr
ordered: true
hints:
  - Cut every absence down to its 2025 part first (move a start in 2024 up to 1 January, an end in 2026 back to 31 December), and drop absences with no 2025 days. Then merge each person's pieces into spells, and measure the spells, not the absences.
  - Sort a person's pieces by start date. A piece starts a new spell only when it starts more than one day after the latest end among all the earlier pieces. The latest end, not the previous piece's end; and "one day after" because dates are inclusive, so a piece starting the day after another ends carries the spell on.
  - "CASE WHEN starts <= MAX(ends) OVER (PARTITION BY employee_id ORDER BY starts, absence_id ROWS BETWEEN UNBOUNDED PRECEDING AND 1 PRECEDING) + 1 THEN 0 ELSE 1 END flags new spells; a running SUM of it numbers them, and a spell has MAX(ends) - MIN(starts) + 1 days."
added: 2026-12-10
---

Copperfern's People team is writing the **2025 absence report**. Leave records overlap all the
time (sick leave in the middle of a booked holiday, short absences logged on top of parental
leave, the odd duplicate), and the report must count each day away once and show how leave was
spread across the year.

Each row of `absences` is one period of leave. `starts_on` and `ends_on` are the first and last
days away, both included. Every `kind` counts the same.

- A day is **on leave** when at least one of the employee's absences covers it. A day covered by
  several absences is still one day.
- A **spell** is a run of consecutive calendar days on leave. Overlapping absences, and
  back-to-back ones (one ends on a day and the next starts the following day), form one spell.
  Any day not on leave separates two spells, weekend or not.
- Only days from 1 January to 31 December 2025, both included, count. An absence that starts in
  2024 or runs into 2026 counts only its 2025 days, and so does a spell that crosses a year end.

For example, annual leave from 2 to 6 June, sick leave from 4 to 10 June and unpaid leave from 11
to 12 June make one spell of 11 days (2 to 12 June). Leave starting again on 16 June is a second
spell.

For each employee, report their days on leave in 2025, their number of spells and their longest
spell.

| Column | Meaning |
|---|---|
| `employee_id` | the employee |
| `leave_days` | the days in 2025 they were on leave, each day counted once |
| `spells` | the number of separate spells of leave in 2025 |
| `longest_spell_days` | the number of 2025 days in their longest spell |

One row per employee with at least one day on leave in 2025. Order by `leave_days`, most first,
then by `employee_id`.
