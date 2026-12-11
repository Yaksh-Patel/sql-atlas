---
id: 87
slug: mandatory-training-still-to-do
title: Mandatory training still to do
difficulty: easy
categories: [anti-joins, subqueries, joins, nulls]
domain: hr
ordered: false
hints:
  - First list every pair that ought to exist, one per current employee per mandatory course, then keep the pairs for which no completion exists. A completion only settles the pair with the same employee and the same course.
  - Contractors' completions have a NULL `employee_id`. A "not in this list" test against a list that holds a NULL is never true, so a whole course's worth of rows can quietly disappear. Asking whether a matching row exists has no such problem.
  - "Pair employees with courses, then keep a pair only when NOT EXISTS (SELECT 1 FROM training_completions t WHERE t.employee_id = e.employee_id AND t.course_code = c.course_code)."
added: 2026-12-10
---

Copperfern's People team is chasing **mandatory training** before the annual audit. Every current
employee has to complete every mandatory course, and the team wants a to-do list of who still owes
which course.

- A **current employee** is a row of `employees` with no `left_on` date. Leavers owe nothing.
- A course in `courses` with `mandatory` true is required of every current employee; the others
  don't matter here.
- `training_completions` has one row each time someone finished a course. Any completion counts,
  however long ago. Rows for contractors have a blank (NULL) `employee_id` and settle nothing for
  anyone.

Each employee and course pair is judged on its own. For example, an employee who has finished
`HS-200` twice and an optional course, but not `DP-200`, owes only `DP-200`.

List every mandatory course each current employee has no completion for.

| Column | Meaning |
|---|---|
| `employee_id` | the current employee |
| `full_name` | their name |
| `course_code` | a mandatory course they have no completion for |

One row per current employee per course they owe; someone up to date has no rows, and if everyone
is up to date the result is empty. Row order doesn't matter.
