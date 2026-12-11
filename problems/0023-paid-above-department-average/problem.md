---
id: 23
slug: paid-above-department-average
title: Paid above their department's average
difficulty: medium
categories: [subqueries, window-functions, joins]
domain: hr
ordered: false
hints:
  - Each person is compared with their own department, so the average has to be worked out per department (by id, not by name), over current staff only.
  - Leavers must be gone before the average is taken, and also from the people returned. An average written alongside each row only sees the rows that survive the filter of its own query.
  - "WHERE left_on IS NULL AND department_id IS NOT NULL, then AVG(salary) OVER (PARTITION BY department_id) in the same SELECT, and keep salary > that average."
added: 2026-12-06
---

Copperfern's People team wants to know who is paid more than is typical **in their own
department**, as a starting point for a pay-equity review.

`employees` keeps everyone who has ever worked here; a person **still works here** when
`left_on` is NULL. New hires waiting to be placed have no `department_id` and belong to no
department. Department names repeat across offices (Engineering in Leeds and in Glasgow), and
each `department_id` is its own department.

A department's **average salary** is the average `salary` of the people who still work in it.
Return every person who still works here and whose salary is strictly greater than that average,
compared with the exact average before any rounding. For example, if Engineering in Leeds has
current staff on 72,000.00, 64,500.00 and 88,000.50 and a leaver on 120,000.00, its average is
74,833.50, and only the 88,000.50 person is returned, above by 13,167.00.

| Column | Meaning |
|---|---|
| `department_id` | the person's department |
| `department_name` | that department's `name` |
| `employee_id` | the person |
| `full_name` | their name |
| `salary` | their salary |
| `department_avg` | the department's average salary, rounded to 2 decimal places |
| `above_by` | salary minus the exact department average, rounded to 2 decimal places |

One row per qualifying person. Row order doesn't matter.
