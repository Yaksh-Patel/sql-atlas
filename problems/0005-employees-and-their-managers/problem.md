---
id: 5
slug: employees-and-their-managers
title: Every employee with their manager
difficulty: easy
categories: [self-joins, joins, nulls]
domain: hr
ordered: false
hints:
  - The manager is also a row in `employees`. Use the table twice, once in the role of the employee and once as the manager, and give each copy its own name.
  - Match the employee's `manager_id` to the manager's `employee_id`, not the other way round. Then ask which kind of join keeps an employee who has no match.
  - FROM employees e LEFT JOIN employees m ON m.employee_id = e.manager_id
added: 2026-12-06
---

Copperfern is printing a staff directory, and each entry should say who the person reports to.

In `employees`, `manager_id` holds the `employee_id` of the person's manager, and every one that
isn't NULL belongs to someone in the table. The chief executive has no manager, and a new hire's
manager may not be recorded yet: in both cases `manager_id` is NULL. Two people can share a name.

List every employee once, with the name of their manager. For example, if Owen (id 4) has
`manager_id` 2 and employee 2 is Matthias, Owen's row is 4, Owen, Matthias; the chief executive's
row has a blank manager name.

| Column | Meaning |
|---|---|
| `employee_id` | the employee |
| `employee_name` | the employee's `full_name` |
| `manager_name` | the manager's `full_name`; blank (NULL) when the employee has no manager recorded |

One row per employee, including those with no manager. Row order doesn't matter.
