## Approach

Reshape the JSON into rows first, then it is a normal "top per group with ties" query. A lateral
`jsonb_each_text` gives one row per key of each post's object, with the tally as text:

```sql
CROSS JOIN LATERAL jsonb_each_text(p.reactions) AS r(reaction, tally)
```

Because it returns text, a JSON number `12` and a JSON string `"12"` both come out as `'12'`,
and a JSON `null` comes out as SQL NULL. So `SUM(r.tally::int)` reads both kinds of tally and
skips the nulls. A post with `{}` gives no rows, which is fine: it adds nothing to any total.

Group by community and reaction, and keep only totals above 0 with `HAVING SUM(r.tally::int) > 0`.
That one condition handles three cases: a reaction whose tallies are all null (its sum is NULL,
and `NULL > 0` is not true), a reaction that only ever has 0, and a community with nothing to
show. Then rank inside each community:

```sql
RANK() OVER (PARTITION BY community_id ORDER BY total DESC)
```

and keep rank 1. `RANK` gives every reaction tied on the highest total rank 1, so all of them
stay.

The alternatives use `jsonb_each` with `#>> '{}'` to get the text of a number or a string, and
compare with the community's `MAX` in a subquery; or unnest only the keys with
`jsonb_object_keys` and read each tally with `->>`, using `MAX(total) OVER (PARTITION BY …)`.

## Common mistakes

- **`ROW_NUMBER` instead of `RANK`.** Tied reactions get 1 and 2, so only one of them is kept.
- **Counting instead of summing.** `COUNT(*)` after the unnest counts the posts that have the
  key, not the people who reacted: one post with 40 likes is "1".
- **Dropping the string tallies.** With `jsonb_each`, `value::int` fails on a JSON string, so it
  is tempting to keep only `jsonb_typeof(value) = 'number'`. That silently loses every `"8"`.
- **No check on the total.** A reaction whose tallies are all null sums to NULL, and in
  `ORDER BY total DESC` NULLs come first, so it is ranked top.
- **`COALESCE` without the check.** Turning NULL into 0 fixes the ranking, but a community whose
  reactions all total 0 still gets rows, every reaction tied at 0.
- **No `PARTITION BY`.** The ranking runs over the whole table, and only the biggest total of
  all communities survives.

## In an interview

Say how you handle each odd value before writing the query: missing key, `{}`, JSON `null`, a
string count. Mention that `->>` and `jsonb_each_text` give text, and that text compares by
characters (`'9' > '10'`), so cast before you sum or compare.
