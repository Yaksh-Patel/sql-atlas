---
id: 4
slug: department-headcount-and-pay
title: Headcount and average pay by department
difficulty: easy
categories: [aggregation, having]
domain: hr
ordered: false
hints:
  - Decide which rows belong in the report before you group. People who have left, and people with no department, don't.
  - The "at least 3 people" rule is about whole departments, so it can only be checked after grouping, and it must count the same people as the headcount.
  - "Rules about people go in WHERE (left_on IS NULL AND department_id IS NOT NULL). The size rule goes in HAVING COUNT(*) >= 3."
added: 2026-12-06
---

Copperfern's People team is preparing a pay review and wants each department's size and typical
salary. Small departments are left out, because an average over one or two people says too much
about those people.

`employees` keeps everyone who has ever worked here. A person **still works here** when
`left_on` is NULL. New hires waiting to be placed have no `department_id` and belong to no
department.

For each department, report how many people still work in it and their average salary, keeping
only departments with at least 3 of them. People who have left count for nothing. For example,
a department of 4 current staff and 1 leaver has a headcount of 4, and the leaver's salary stays
out of the average; one of 2 current staff and 3 leavers is left out.

| Column | Meaning |
|---|---|
| `department_id` | the department |
| `headcount` | number of people in it who still work here |
| `avg_salary` | their average `salary`, rounded to 2 decimal places |

One row per department with a headcount of 3 or more; if none qualifies, no rows. Row order
doesn't matter.
