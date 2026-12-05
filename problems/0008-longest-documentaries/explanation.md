## Approach

Three filters, a sort with a tie-breaker, then a limit. The filters keep documentaries from 2015
to 2019 (`BETWEEN` includes both ends) that have a runtime. The sort carries the rest:

```sql
ORDER BY runtime_minutes DESC, title_id
LIMIT 5;
```

`LIMIT` keeps the first five rows of whatever order you give it. Without `title_id` as a second
key, titles with equal runtimes can come out in any order, and when the tie falls on fifth place
the database picks which one survives. Run the same query on the same data stored differently
and you can get a different answer.

## Common mistakes

- **No tie-breaker.** `ORDER BY runtime_minutes DESC LIMIT 5` returns tied titles in an
  arbitrary order and cuts a tie at fifth place arbitrarily.
- **Treating 2019 as an exclusive end.** `release_year < 2019` is the half-open habit from date
  ranges, but here the years are whole values and 2019 is included. `BETWEEN 2015 AND 2019` or
  `<= 2019` is right.
- **Forgetting the NULL runtimes.** In Postgres, `DESC` sorts NULLs first, so titles with no
  runtime take the top places.
- **`NULLS LAST` without a filter.** It fixes the order, but when fewer than five titles have a
  runtime the NULL rows fill the remaining places.
- **`RANK() <= 5`.** Every title tied at fifth place gets rank 5, so you can get six or seven
  rows. The statement asks for exactly five.

## In an interview

When you write a top-N query, say what happens on a tie at the cut-off and pick a rule: keep all
ties (`RANK`, or `FETCH FIRST n ROWS WITH TIES`) or break them on a unique column. Also mention
where NULLs sort: last for `ASC` and first for `DESC` in Postgres, which is the opposite of some
other databases.
