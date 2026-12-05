---
id: 5
slug: employees-and-their-managers
title: Every employee with their manager
difficulty: easy
categories: [self-joins, joins, nulls]
domain: hr
ordered: false
hints:
  - The manager is also a row in employees. Join the table to itself, with a different alias for each role.
  - Match the employee's manager_id to the manager's employee_id. Which join keeps an employee who has no match?
  - FROM employees e LEFT JOIN employees m ON m.employee_id = e.manager_id
added: 2026-12-06
---

Copperfern is printing a staff directory, and each entry should say who the person reports to.

In the `employees` table, `manager_id` holds the `employee_id` of the person's manager. The chief
executive has no manager, and occasionally a new hire's manager hasn't been recorded yet: in
both cases `manager_id` is NULL. Every `manager_id` that is not NULL belongs to someone in the
table. Two people can share a name.

List **every** employee once, with the name of their manager. When `manager_id` is NULL, show
NULL as the manager's name; those people must still be listed.

**Output columns**, in this order:

| Column | Meaning |
|---|---|
| `employee_id` | the employee |
| `employee_name` | the employee's `full_name` |
| `manager_name` | the manager's `full_name`, or NULL when the employee has no manager recorded |

Return one row per employee. Row order doesn't matter.
