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
  - The "at least 3 people" rule is about whole departments, so it can only be checked after grouping.
  - Rules about people go in WHERE, before grouping. The size rule goes in HAVING COUNT(*) >= 3, after it.
added: 2026-12-06
---

Copperfern's People team is preparing a pay review and wants a quick view of each department's
size and typical salary. Small departments are left out, because an average over one or two
people says too much about those people.

The `employees` table keeps everyone who has ever worked here. A person **still works here**
when `left_on` is NULL; leavers keep their row with the date they left. New hires waiting to be
placed have no department (`department_id` is NULL) and belong to no department.

For each department, report its **headcount** (the number of people who still work in it) and
the **average salary** of those people. Leavers count for nothing: not in the headcount, not in
the average. Keep only departments whose headcount is **at least 3**.

**Output columns**, in this order:

| Column | Meaning |
|---|---|
| `department_id` | the department |
| `headcount` | number of people in the department who still work here |
| `avg_salary` | their average `salary`, rounded to 2 decimal places with `ROUND(…, 2)` |

Return one row per department with a headcount of 3 or more. Row order doesn't matter.
