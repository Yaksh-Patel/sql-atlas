## Approach

The answer needs a row for every clinic and every active visit type, including pairs where
nothing happened. Rows that don't exist in `appointments` can't come out of `appointments`, so
build the grid from the two small tables first: a `CROSS JOIN` of `clinics` and `visit_types`
pairs every clinic with every type, and `WHERE v.is_active` keeps only the types still offered.
Filtering the grid in `WHERE` is safe, because it removes whole columns of the grid, not
empty cells.

Then fill the grid in with a `LEFT JOIN`, and put everything about *which appointments count*
into its `ON` clause:

```sql
LEFT JOIN appointments a
       ON a.clinic_id = c.clinic_id AND a.visit_type = v.visit_type
      AND a.status = 'completed'
      AND a.scheduled_at >= '2025-03-01' AND a.scheduled_at < '2025-04-01'
```

A cell with no matching appointment keeps one row, with NULL in every `appointments` column.
`COUNT(a.appointment_id)` counts only non-NULL values, so that row adds nothing and the cell
shows `0`.

The month runs up to but not including midnight on 1 April, so a visit at 20:45 on 31 March is
in and one at 07:00 on 1 April is out. Counting first and joining the counts onto the grid with
`COALESCE(visits, 0)` works just as well.

## Common mistakes

- **Grouping `appointments` on its own**, or **`INNER JOIN`ing it onto the grid.** Either way
  only the cells with at least one completed March visit come out; the zeros the team asked for
  are missing.
- **`COUNT(*)`.** The unmatched row of an empty cell is still a row, so every empty cell shows
  `1`.
- **Status or month in `WHERE`.** `WHERE` runs after the join, and an empty cell's NULL
  `scheduled_at` fails `>= '2025-03-01'`, so its row is thrown away and the `LEFT JOIN` might as
  well be an inner join.
- **Patching that with `OR a.appointment_id IS NULL`.** It rescues cells that matched nothing at
  all, but a cell whose only appointments were cancelled, or fell in February, did match: those
  rows fail the filter and the cell vanishes.
- **Forgetting `is_active`.** Withdrawn visit types come back as extra columns of the grid.

## In an interview

Say out loud where each condition goes: conditions that shape the grid (`is_active`) go in
`WHERE`; conditions that pick the facts (status, month) go in the `ON` of the outer join. And
mention the size of the grid before you build it: clinics times types is small here, but a cross
join of two big tables multiplies, so check it is what you want.
