---
id: 72
slug: headcount-by-level-with-subtotals
title: Headcount by level, with subtotals
difficulty: medium
categories: [aggregation, nulls, case-when]
domain: hr
ordered: true
hints:
  - "One grouping can produce several levels of detail at once: a row per department and level, a row per department, and one row for everything. Group the department's id and name together, so they roll up as one unit."
  - "In a subtotal row, the columns that were added up come out NULL. The unplaced new hires also have a NULL department, so a NULL alone can't tell you which kind of row you are on. Postgres has a function that says whether a column was added up in this row; use it for the labels and for the order."
  - "GROUP BY ROLLUP ((d.department_id, d.name), e.level), with CASE WHEN GROUPING(e.level) = 1 THEN 'All levels' ELSE e.level END, and ORDER BY GROUPING(d.department_id), d.department_id NULLS LAST, GROUPING(e.level), e.level."
added: 2026-12-10
---

Copperfern's People team sends the board a headcount table every quarter: how many people
currently work in each department at each career level, with a subtotal for every department and
a grand total at the bottom.

A person still works here when `left_on` is blank (NULL); leavers count nowhere. Two departments
can share a name, so each `department_id` is its own department. New hires not yet placed have
no `department_id`; they still count, in a group of their own called `Unassigned`.

The report has three kinds of row:

1. one per department and level with at least one current employee, with that level's headcount;
2. one subtotal per department with any current staff: `level` is `All levels`;
3. one grand total: `department_id` blank, `department` is `All departments`, `level` is
   `All levels`, covering everyone who still works here.

The Unassigned group gets rows of the first two kinds, with `department_id` blank, and appears
only if someone current is unplaced. No row has a headcount of 0.

For example, department 15, Support, with two current staff at `L1` and one at `L4`, gives the
block `L1` 2, `L4` 1, then `All levels` 3.

| Column | Meaning |
|---|---|
| `department_id` | the department; blank (NULL) for Unassigned and the grand total |
| `department` | the department's `name`, or `Unassigned`, or `All departments` |
| `level` | the level, such as `L3`, or `All levels` |
| `headcount` | how many current employees the row covers |

Order in blocks: departments by `department_id`, lowest first, then the Unassigned block, then
the grand total last. Within a block, level rows go from `L1` to `L6`, then the `All levels` row.
