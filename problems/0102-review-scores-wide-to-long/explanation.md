## Approach

The data is **wide** (one column per quarter) but the question is about quarters, so turn it
**long** first: one row per employee, year and quarter. A `LATERAL` join to a `VALUES` list
does that in one pass, and the same `WHERE` drops the quarters nobody reviewed:

```sql
CROSS JOIN LATERAL (VALUES (1, r.q1_score), (2, r.q2_score),
                           (3, r.q3_score), (4, r.q4_score)) AS q (quarter, score)
WHERE q.score IS NOT NULL
```

Each `VALUES` row can read the outer row's columns because of `LATERAL`, so every review row
fans out into four quarter rows, and the filter keeps only the real scores.

From there it is a top-1-per-group problem. Number each person's quarters with
`ROW_NUMBER() OVER (PARTITION BY employee_id ORDER BY score DESC, review_year, quarter)`: highest
score first, and among equal scores the earliest year, then the earliest quarter. A plain
`COUNT(*) OVER (PARTITION BY employee_id)` beside it counts the reviewed quarters, because the
unreviewed ones are already gone. Keep row 1.

People whose rows are all NULL have no rows left after the filter, so they drop out on their
own.

You can also stay wide: `GREATEST(q1_score, q2_score, q3_score, q4_score)` skips NULLs in
Postgres, so it gives each year's best score, and a `CASE` finds the first quarter holding it.
It works, but every later question about the quarters needs another four-way `CASE`; the long
shape is easier to build on.

## Common mistakes

- **Leaving the NULL quarters in.** `ORDER BY score DESC` sorts NULLs **first** in Postgres
  (they count as larger than any value), so anyone with a missing quarter gets an empty
  quarter as their best.
- **Patching the sort with `NULLS LAST` instead of filtering.** The best pick is then right, but
  `COUNT(*)` counts four quarters a year, and someone never reviewed still gets a row with a
  NULL best score. Filter once and both problems go away.
- **`RANK()` or `DENSE_RANK()` = 1.** Every quarter sharing the top score ranks 1, so a person
  with two 5s gets two rows. The tie needs a rule, and `ROW_NUMBER` with the rule in its
  `ORDER BY` applies it.
- **Breaking ties by quarter, then year.** `ORDER BY score DESC, quarter, review_year` makes
  Q1 2025 look earlier than Q3 2024. Time order is year first.

## In an interview

Say early that NULL means "not reviewed", not a low score, and that you'll filter it out before
ranking: it shows you know where NULLs sort. If asked how to go back to wide, that's
conditional aggregation: `MAX(score) FILTER (WHERE quarter = 1) AS q1_score`, and so on, grouped
by employee and year.
