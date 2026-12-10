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
  - "Flag a new spell with CASE WHEN starts <= MAX(ends) OVER (PARTITION BY employee_id ORDER BY starts, absence_id ROWS BETWEEN UNBOUNDED PRECEDING AND 1 PRECEDING) + 1 THEN 0 ELSE 1 END, number the spells with a running SUM of the flags, and give each spell MAX(ends) - MIN(starts) + 1 days."
added: 2026-12-10
---

Copperfern's People team is writing the **2025 absence report**. Leave records overlap all the
time: someone off sick in the middle of a booked holiday has two rows covering the same days, a
long parental leave can swallow shorter absences logged on top of it, and the odd absence was
entered twice. The report must count each day away **once**, and show how leave was spread
across the year.

Each row of `absences` is one period of leave. `starts_on` and `ends_on` are the first and last
days away, **both included** (a one-day absence has them equal). Every `kind` counts the same.

- A day is **on leave** for an employee if at least one of their absences covers it. A day
  covered by two or three absences is still one day.
- A **spell** is a run of consecutive calendar days on leave. Absences that overlap, and
  absences that are **back to back** (one ends on a day and the next starts the following day),
  form a single spell. Any day not on leave separates two spells, weekend or not: leave ending on
  a Friday and leave starting the next Monday are two spells.
- The report covers **2025 only**: 1 January to 31 December 2025, both included. Absences can
  start in 2024 or run on into 2026; only their 2025 days count, and a spell that crosses the
  year end is measured by its 2025 days.

For example, annual leave from 3 to 7 March 2025 plus sick leave from 5 to 11 March 2025 is one
spell of **9** days (3 to 11 March), not 12.

**Output columns**, in this order:

| Column | Meaning |
|---|---|
| `employee_id` | the employee |
| `leave_days` | the number of days in 2025 they were on leave, each day counted once (an integer) |
| `spells` | the number of separate spells of leave in 2025 (an integer) |
| `longest_spell_days` | the number of 2025 days in their longest spell (an integer) |

Return one row per employee with at least one day on leave in 2025; someone whose leave all fell
in other years has no row. Order the rows by `leave_days` from most to fewest, then by
`employee_id` (`ORDER BY leave_days DESC, employee_id`).
