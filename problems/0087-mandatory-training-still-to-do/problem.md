---
id: 87
slug: mandatory-training-still-to-do
title: Mandatory training still to do
difficulty: easy
categories: [anti-joins, subqueries, joins, nulls]
domain: hr
ordered: false
hints:
  - First list every pair that ought to exist, one per current employee per mandatory course, then keep the pairs for which no completion exists. A completion only settles the pair with the same employee **and** the same course.
  - Contractors' completions have a NULL `employee_id`. If you write `employee_id NOT IN (subquery)` and the subquery returns a NULL, the test is never true, so a whole course's worth of rows disappears. NOT EXISTS has no such problem.
  - "Pair them with employees CROSS JOIN courses, then keep a pair only when NOT EXISTS (SELECT 1 FROM training_completions t WHERE t.employee_id = e.employee_id AND t.course_code = c.course_code)."
added: 2026-12-10
---

Copperfern's People team is chasing **mandatory training** before the annual audit. Every
current employee has to complete every course marked mandatory in the course catalogue, and the
team wants a to-do list: who still owes which course.

- `courses` is the catalogue. A course with `mandatory = true` is required of every current
  employee; the other courses (first aid, software skills and so on) are optional and don't
  matter here.
- `training_completions` has one row each time someone finished a course. Any completion
  counts, however long ago, and a course finished twice is simply done. Contractors take some
  courses alongside staff: their rows have `employee_id` NULL and their name in
  `contractor_name`. They are not employees and have nothing to do with anyone's to-do list.
- A **current employee** is a row of `employees` whose `left_on` is NULL. Leavers owe nothing.

Each pair is judged on its own: finishing one mandatory course (or any optional course) does
nothing for a different mandatory course.

**Output columns**, in this order:

| Column | Meaning |
|---|---|
| `employee_id` | the current employee |
| `full_name` | their name |
| `course_code` | a mandatory course they have no completion for |

Return one row per current employee per mandatory course they haven't completed. Someone who
owes two courses has two rows; someone who is up to date has none. If everyone is up to date,
the result is empty. Row order doesn't matter.
