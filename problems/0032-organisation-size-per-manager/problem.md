---
id: 32
slug: organisation-size-per-manager
title: The size of each manager's organisation
difficulty: hard
categories: [recursive-ctes, self-joins, aggregation]
domain: hr
ordered: true
hints:
  - A manager's organisation is everyone you reach by following `manager_id` downwards, any number of steps. A fixed number of self-joins can't reach any depth; a recursive CTE can.
  - Carry two things through the recursion, the manager you started from and how many levels down you are, and leave leavers out at every step. Each current employee is one level below their own manager.
  - "Start from `SELECT manager_id AS root_id, employee_id AS member_id, 1 AS depth FROM employees WHERE left_on IS NULL AND manager_id IS NOT NULL`, step down with `depth + 1`, then group by `root_id`."
added: 2026-12-06
---

Copperfern's People team is redrawing the organisation chart. For each manager they want to know
how big their part of the company is: not just their own team, but everyone beneath them.

`employees` keeps everyone who has ever worked here. Someone **still works here** when `left_on`
is blank (NULL). Leavers keep their row and their old `manager_id`, but they are not part of
anyone's organisation. A current employee's manager is always a current employee, or blank for
the chief executive and the odd new hire whose manager isn't recorded yet; each person with no
manager heads a separate tree. There are no cycles.

A **manager** is a current employee with at least one current direct report. Their
**organisation** is every current employee beneath them, directly or through any number of
managers in between; the manager is not part of it. A direct report is 1 level below, their
reports are 2 levels below, and so on.

For example, Dev manages Felix and Marta, Felix manages Yusuf, Yusuf manages Noor, and Marta's
only report has left. Dev has 2 direct reports, 4 people in his organisation and 3 levels below
him; Felix has 1, 2 and 2; Yusuf has 1, 1 and 1. Marta is not a manager.

Report the size and depth of every manager's organisation.

| Column | Meaning |
|---|---|
| `employee_id` | the manager |
| `full_name` | the manager's name |
| `direct_reports` | the number of current employees who report to them directly |
| `total_reports` | the number of current employees in their organisation, at any depth |
| `levels_below` | how many levels below them the deepest person in their organisation is |

One row per manager. Order by `total_reports`, highest first, then by `employee_id`, lowest
first.
