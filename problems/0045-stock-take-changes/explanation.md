## Approach

First get each stock take down to one row per item. The cleaned code is the key, and the
item's total is the sum of its lines, with an all-blank item counting as 0:

```sql
SELECT upper(trim(item_code)) AS item_code, COALESCE(SUM(quantity), 0) AS quantity
FROM previous_count
GROUP BY upper(trim(item_code))
```

`SUM` already skips a blank line next to a counted one; the `COALESCE` matters for an item
whose only lines are blank, which would otherwise total NULL.

Then put the two sets of totals side by side with a `FULL JOIN` on the code. An item on only one
side comes back with NULLs for the other, which is exactly what tells `added` from `removed` in
the `CASE`. Keep the rows whose totals differ, counting "missing" as different from any number:

```sql
WHERE p.quantity IS DISTINCT FROM l.quantity
```

Because both totals are already non-NULL for an item that is present, the only NULLs left are
for items that are missing, and `IS DISTINCT FROM` keeps those rows.

The same answer comes from set operations: `latest EXCEPT prev` on codes gives the added items,
`prev EXCEPT latest` the removed ones, and `(code, total)` pairs in `prev EXCEPT latest`, limited
to codes still on the latest stock take, give the changed ones. Stack the three labelled lists
with `UNION ALL` and join the totals back on.

## Common mistakes

- **`WHERE p.quantity <> l.quantity` after the full join.** For an added or removed item one
  side is NULL, so the comparison is NULL and the row is dropped: the full join quietly becomes
  an inner join and only the changed items are left.
- **No `COALESCE` on the totals.** With `IS DISTINCT FROM`, an item left blank last time and
  counted as 0 now is reported as changed, and blank totals print as NULL instead of 0. With
  `<>`, a change from blank to 15 is NULL rather than true, so it is missed.
- **Not trimming the codes.** `upper()` fixes the case but `' MSK-10'` still isn't `'MSK-10'`,
  so one unchanged item turns into a `removed` row and an `added` row. Trimming without
  `upper()` fails the same way on `'bib-60'`.
- **Comparing lines instead of totals.** Joining the raw lines pairs every line of an item on
  one side with every line on the other, so an item on two shelves gives several rows, and an
  unchanged total split differently looks changed.
- **`UNION` instead of `UNION ALL`** when stacking the lines. `UNION` removes duplicates, so two
  boxes of 50 on the same stock take become one, and the total halves.
- **`EXCEPT` the wrong way round.** `A EXCEPT B` is what is in `A` and not in `B`: the previous
  stock take minus the latest one is what was removed, not what was added.

## In an interview

Say early what the key is and whether it is unique. Here it isn't (several lines per item), and
it needs cleaning, so the first step is to clean and aggregate, and only then compare. Also ask
how a missing value compares: whether blank means 0 or "not counted" changes the answer.
`IS DISTINCT FROM` is the comparison to reach for whenever either side may be NULL, and it is
also how `EXCEPT` and `UNION` compare rows: two NULLs count as the same.
