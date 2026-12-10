## Approach

Leavers go first, in `WHERE e.left_on IS NULL`, so every row, subtotal and total counts the
same people. A `LEFT JOIN` to `departments` keeps the unplaced new hires; an inner join would
drop them from the grand total too.

`ROLLUP` then produces all three kinds of row from one `GROUP BY`. Putting the department's id
and name in brackets makes them one unit, so they roll up together and the name can be shown:

```sql
GROUP BY ROLLUP ((d.department_id, d.name), e.level)
```

This gives the grouping sets `(department, level)`, `(department)` and `()`, which are exactly
the level rows, the subtotals and the grand total.

The labels are where the care goes. In a subtotal row ROLLUP sets `e.level` to NULL, and in the
grand total it sets the department to NULL as well. But the unplaced new hires already have a
NULL department, so a NULL by itself is ambiguous. `GROUPING(col)` answers the real question,
"was this column added up in this row?", with 1 or 0:

```sql
CASE WHEN GROUPING(d.department_id) = 1 THEN 'All departments'
     ELSE COALESCE(d.name, 'Unassigned') END
```

Here `COALESCE` is safe, because by then the row is known to be a real department group and the
only NULL name left is the unplaced one. The same `GROUPING()` calls drive the order:
`GROUPING(d.department_id), d.department_id NULLS LAST, GROUPING(e.level), e.level` puts each
subtotal after its levels, Unassigned after the real departments and the grand total last.

The alternatives write the sets out with `GROUPING SETS`, label the unplaced staff in a CTE
before rolling up (then the only NULLs are ROLLUP's own), or glue three plain `GROUP BY`
queries together with `UNION ALL` and a sort key.

## Common mistakes

- **`COALESCE` on the rolled-up columns.** `COALESCE(d.name, 'All departments')` can't tell the
  grand total from the unplaced staff: their level rows and subtotal all come out as
  `All departments`, and the `Unassigned` label never appears.
- **`IS NULL` tests instead of `GROUPING()`.** "Department NULL and level NULL means grand
  total" is also true of the Unassigned subtotal, which ends up labelled `All departments`.
- **`CUBE` instead of `ROLLUP`.** CUBE adds every combination, including a row per level across
  all departments, which the report doesn't have.
- **`GROUP BY department, ROLLUP (level)`.** It rolls the levels up inside each department but
  never across departments, so the grand total is missing.
- **Counting leavers.** Without the `left_on` filter every figure is too big, and a department
  whose staff have all left still shows up.
- **Sorting by the labelled text.** `ORDER BY department_id, level` on the output puts
  `All levels` before `L1`, because `A` sorts before `L`, so each subtotal lands on top of its
  block.

## In an interview

Mention that `ROLLUP`'s NULLs and the data's own NULLs look the same in the output, and that
`GROUPING()` is the way to tell them apart; it is the point of the question. Say too that
`ROLLUP (a, b)` follows a hierarchy (a, then a and b) while `CUBE` gives every combination, and
that grouping sets over an empty table still return the grand-total row, with a count of 0.
