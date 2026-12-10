---
id: 72
slug: headcount-by-level-with-subtotals
title: Headcount by level, with subtotals
difficulty: medium
categories: [aggregation, nulls, case-when]
domain: hr
ordered: true
hints:
  - "One GROUP BY can produce several levels of detail at once: GROUP BY ROLLUP (a, b) gives a row per (a, b), a row per a, and one row for everything. Group by the department's id and name together, so they roll up as one: ROLLUP ((d.department_id, d.name), e.level)."
  - "In a subtotal row, ROLLUP puts NULL in the columns it has added up. The unplaced new hires also have a NULL department, so a NULL alone can't tell you which kind of row you are on."
  - "GROUPING(e.level) is 1 on the rows where ROLLUP added up the levels and 0 where the level is a real one, NULL or not. Use it in a CASE for the labels, and in the ORDER BY: GROUPING(d.department_id), d.department_id NULLS LAST, GROUPING(e.level), e.level."
added: 2026-12-10
---

Copperfern's People team sends the board a headcount table every quarter. It shows how many
people currently work in each department at each career level, with a subtotal for every
department and a grand total at the bottom, so the board can read the levels across and the
departments down without adding anything up themselves.

- `departments` lists the departments. Two departments can share a name (Engineering in Leeds
  and Engineering in Bristol are different departments), so tell them apart by `department_id`.
- `employees` keeps everyone who has ever worked here. A person **still works here** when
  `left_on` is NULL; leavers keep their row and count nowhere in this report.
- `level` is a person's career level, one of `L1` (graduate) to `L6` (director); it is never NULL.
- New hires still waiting to be placed have no department (`department_id` is NULL). They are
  current staff, so they count, in a group of their own labelled **`Unassigned`**.

The report has three kinds of row:

1. **One row per department and level** that has at least one current employee, with that
   level's headcount.
2. **One subtotal row per department** with at least one current employee: `level` is
   `All levels` and `headcount` is the department's total.
3. **One grand-total row**: `department_id` is NULL, `department` is `All departments`, `level`
   is `All levels` and `headcount` is everyone who still works here.

The Unassigned group gets rows of the first two kinds like any department, with
`department_id` NULL and `department` = `Unassigned`. It appears only if at least one current
employee is unplaced. A department with no current employees has no rows, and there are no rows
with a headcount of 0.

**Output columns**, in this order:

| Column | Meaning |
|---|---|
| `department_id` | the department; NULL for the Unassigned group and for the grand total |
| `department` | the department's `name`, or `Unassigned`, or `All departments` (text) |
| `level` | the level, such as `L3`, or `All levels` on a subtotal or the grand total (text) |
| `headcount` | the number of current employees the row covers (an integer) |

**Order** the rows in blocks, one block per department by `department_id` ascending, then the
Unassigned block, then the grand-total row last. Inside each block, the level rows come first
in level order (`L1` to `L6`), and the block's `All levels` row comes after them.

For example, the sample's first block is Engineering (10): `L2` 1, `L3` 2, `L5` 1, then
`All levels` 4.
