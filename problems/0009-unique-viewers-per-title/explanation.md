## Approach

Start from `titles` so that every title is listed, outer-join its plays, and count two different
things per title:

```sql
COUNT(DISTINCT p.viewer_id) AS unique_viewers,
COUNT(p.play_id)            AS plays
```

`COUNT(DISTINCT …)` counts each viewer once however many times they played the title. Both
counts skip NULLs, so an unplayed title, whose only joined row is all NULLs on the `plays` side,
gets 0 for each.

Counting inside `plays` first (`GROUP BY title_id`) and then left-joining `titles` also works, as
long as you turn the missing counts into 0 with `COALESCE`.

## Common mistakes

- **No `DISTINCT`.** `COUNT(p.viewer_id)` counts plays, so a viewer who rewatches a title five
  times counts as five viewers.
- **`INNER JOIN`.** Titles with no plays have nothing to join to and vanish. The statement asks
  for every title.
- **`COUNT(*)` after a `LEFT JOIN`.** The outer join produces one row for an unplayed title, and
  `COUNT(*)` counts it, so the title shows 1 play. Count a column from `plays` instead.
- **No `COALESCE` after joining pre-aggregated counts.** A title missing from the subquery gets
  NULL, not 0.
- **De-duplicating the plays first, then counting both columns.** `SELECT DISTINCT viewer_id,
  title_id` is right for viewers, but the play count from those rows loses every rewatch.

## In an interview

Say what grain each count is at: plays are rows, viewers are distinct values. Mention that
`COUNT(DISTINCT …)` is not affected by duplicate rows from a join, but `COUNT(*)` and `SUM` are,
which is why a join that multiplies rows can leave one column right and another wrong.
