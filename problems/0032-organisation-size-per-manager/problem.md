---
id: 32
slug: organisation-size-per-manager
title: The size of each manager's organisation
difficulty: hard
categories: [recursive-ctes, self-joins, aggregation]
domain: hr
ordered: true
hints:
  - A manager's organisation is everyone you reach by following `manager_id` downwards, any number of steps. A fixed number of self-joins can't go to any depth; a recursive CTE can.
  - "Carry two things through the recursion: the manager you started from, and how many levels down you are. Each current employee is one level below their own manager."
  - "Start from `SELECT manager_id AS root_id, employee_id AS member_id, 1 AS depth FROM employees WHERE left_on IS NULL AND manager_id IS NOT NULL`, step down to each member's current reports with `depth + 1`, then group by `root_id`."
added: 2026-12-06
---

Copperfern's People team is redrawing the organisation chart and wants to know how big each
manager's part of the company really is: not just their own team, but everyone beneath them.

The `employees` table keeps everyone who has ever worked here. A person **still works here** when
`left_on` is NULL; leavers keep their row, and their `manager_id` still shows who they reported
to when they left. Leavers are not part of anyone's organisation.

`manager_id` is the `employee_id` of the person's manager. You can rely on the following:

- When someone leaves, their reports are moved to another manager, so a current employee's
  `manager_id` is always a current employee, or NULL.
- `manager_id` is NULL for the chief executive and for the odd new hire whose manager hasn't been
  recorded yet. Each person with no manager recorded is the top of a separate tree.
- There are no cycles: following `manager_id` upwards from anyone always ends at a person whose
  `manager_id` is NULL.

A **manager** is a current employee with at least one current direct report (a current employee
whose `manager_id` is them). A manager's **organisation** is everyone who still works here and
reports to them directly or through any number of levels of managers in between. The manager is
not part of their own organisation. A direct report is **one level** below their manager, a
direct report's direct report is two levels below, and so on.

For every manager, report how many direct reports they have, how many people are in their
organisation in total, and how many levels deep it goes (the number of levels from the manager
down to the lowest person beneath them: 1 when all of their organisation reports to them
directly).

**Output columns**, in this order:

| Column | Meaning |
|---|---|
| `employee_id` | the manager |
| `full_name` | the manager's name |
| `direct_reports` | the number of current employees whose `manager_id` is this manager |
| `total_reports` | the number of current employees in their organisation, at any depth |
| `levels_below` | how many levels the deepest person in their organisation is below them |

Return one row per manager; current employees with no current reports don't appear. Order the
rows by `total_reports` descending, then by `employee_id` ascending.
