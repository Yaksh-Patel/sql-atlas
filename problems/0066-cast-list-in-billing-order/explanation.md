## Approach

Start from `titles`, so every qualifying title has a row before any credit is looked at, and
`LEFT JOIN` the credits. Group by title and let `STRING_AGG` glue the names together:

```sql
STRING_AGG(c.performer, ', ' ORDER BY c.billing_position) AS cast_list
```

- The second argument is the separator, placed only *between* names, so there is no trailing
  comma to trim.
- The `ORDER BY` inside the brackets belongs to the aggregate. It decides the order of the names
  within one string, and it is separate from the query's final `ORDER BY title_id`, which orders
  the rows.
- For a title with no credits, the `LEFT JOIN` produces one row with `c.performer` NULL.
  `STRING_AGG` skips NULLs, has nothing left to join, and returns NULL, which is exactly what the
  statement asks for.

Group by `title_id` (adding `name` too, or relying on `title_id` being the primary key), never
by `name` alone: two titles can share a name.

## Common mistakes

- **No `ORDER BY` inside `STRING_AGG`.** Rows in a group come in whatever order the engine reads
  them, which here is roughly the order they were loaded. It can look right on tidy data and
  break on the next import.
- **No final `ORDER BY`.** Here the rows happen to come back in `title_id` order anyway, because
  Postgres sorts the rows by the grouping columns to build each ordered `STRING_AGG`. That is a
  side effect of the plan, not a promise: nothing guarantees it, and a different plan or engine
  returns the rows in another order. Keep the `ORDER BY title_id`.
- **Inner join.** `JOIN cast_credits` drops titles with no credits, so they disappear from the
  page instead of showing an empty cast line.
- **Ordering by name.** `ORDER BY c.performer` gives an alphabetical list, not the billing.
- **The separator.** `','` gives `Mara Quist,Idris Fenwick`; the page needs `', '`. Text is
  compared exactly.
- **`> 2021 AND < 2023`.** "From 2021 to 2023" includes both ends; `BETWEEN 2021 AND 2023` does.
- **`GROUP BY name`.** Two dramas called `Low Tide` merge into one row with both casts mixed.

## In an interview

Mention that ordered string aggregation is spelled differently across databases: Postgres has
`STRING_AGG(x, ', ' ORDER BY y)`, MySQL `GROUP_CONCAT(x ORDER BY y SEPARATOR ', ')`, and SQL
Server and Oracle `STRING_AGG(x, ', ') WITHIN GROUP (ORDER BY y)` / `LISTAGG`. Whatever the
spelling, say out loud that without the ordering clause the order is not guaranteed.
