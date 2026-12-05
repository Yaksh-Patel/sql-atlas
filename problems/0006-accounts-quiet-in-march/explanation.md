## Approach

This is an anti-join: keep each account for which **no** March transaction exists. `NOT EXISTS`
says that directly, and a half-open range covers every moment of March without guessing the
last second:

```sql
WHERE t.account_id = a.account_id
  AND t.posted_at >= '2025-03-01' AND t.posted_at < '2025-04-01'
```

`NOT EXISTS` is also safe with the unmatched transactions: a row with a NULL `account_id` never
equals any account, so it simply never matches. A `LEFT JOIN` works too, as long as the March
condition goes in the `ON` clause and the `WHERE` only checks `t.txn_id IS NULL`.

## Common mistakes

- **`NOT IN` over a list with a NULL.** `5002 NOT IN (5001, NULL)` is not true but unknown,
  because 5002 might equal the unknown value. One unmatched transaction in March empties the
  whole result. Filter `account_id IS NOT NULL` in the subquery, or use `NOT EXISTS`.
- **The March filter in `WHERE` after a `LEFT JOIN`.** The accounts you want are the ones the
  join padded with NULLs, and `t.posted_at >= …` is never true for NULL, so they are all thrown
  away. Conditions on the right-hand table of an anti-join belong in `ON`.
- **`BETWEEN '2025-03-01' AND '2025-03-31'`.** The upper bound is midnight at the *start* of
  31 March, so a transaction later that day is missed and its account looks quiet.
- **`BETWEEN '2025-03-01' AND '2025-04-01'`.** `BETWEEN` includes both ends, so a transaction at
  exactly midnight on 1 April counts as March.
- **`EXTRACT(MONTH FROM posted_at) = 3`.** That is every March, not March 2025.
- **Forgetting the period.** Accounts with no transactions *ever* are only part of the answer;
  an account busy in February but silent in March is quiet too.

## In an interview

Prefer `NOT EXISTS` for "has no matching row" and say why: it can't be broken by a NULL the way
`NOT IN` can. For time ranges, say you use `>= start AND < next_start`; it works for dates and
timestamps alike.
