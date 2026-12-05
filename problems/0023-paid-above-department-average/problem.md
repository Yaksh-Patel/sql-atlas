---
id: 23
slug: paid-above-department-average
title: Paid above their department's average
difficulty: medium
categories: [subqueries, window-functions, joins]
domain: hr
ordered: false
hints:
  - Each person is compared with their own department, so the average has to be worked out per department, over current staff only.
  - Leavers must be gone before the average is taken. A window function sees whatever rows survive the WHERE of its own SELECT.
  - "WHERE left_on IS NULL ... AVG(salary) OVER (PARTITION BY department_id), then keep salary > that average."
added: 2026-12-06
---

Copperfern's People team wants to know who is paid more than is typical **in their own
department**, as a starting point for a pay-equity review.

The `employees` table keeps everyone who has ever worked here. A person **still works here** when
`left_on` is NULL. New hires waiting to be placed have no department (`department_id` is NULL)
and belong to no department. Department names are not unique: Copperfern has an Engineering
department in more than one office, and each is a separate department with its own
`department_id`.

A department's **average salary** is the average `salary` of the people who still work in it.
Leavers don't count towards it.

Return every person who still works here and whose `salary` is **strictly greater** than their
department's average salary. Compare against the exact average, not a rounded one.

**Output columns**, in this order:

| Column | Meaning |
|---|---|
| `department_id` | the person's department |
| `department_name` | that department's `name` |
| `employee_id` | the person |
| `full_name` | their name |
| `salary` | their salary |
| `department_avg` | the department's average salary, rounded with `ROUND(…, 2)` |
| `above_by` | `salary` minus the exact department average, rounded with `ROUND(…, 2)` |

Return one row per qualifying person. Row order doesn't matter.
