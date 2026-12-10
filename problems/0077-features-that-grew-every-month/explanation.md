## Approach

Three steps: count, fill the gaps, compare.

1. **Count** distinct users per feature and month inside the window, grouping on
   `date_trunc('month', used_at)`. `COUNT(DISTINCT user_id)` makes repeat uses by one person
   count once.
2. **Fill the gaps.** A month nobody used the feature simply has no row in that count, and a
   comparison can't see a row that isn't there. Build the full grid instead: every feature
   crossed with the six months from `generate_series`, then `LEFT JOIN` the counts and turn a
   missing count into 0 with `COALESCE`.
3. **Compare** each month with the one before it, inside each feature, and keep features where
   no month fails:

```sql
LAG(users) OVER (PARTITION BY feature ORDER BY month) AS prev_users
…
HAVING COUNT(*) FILTER (WHERE users <= prev_users) = 0
```

January's `prev_users` is NULL, so `users <= prev_users` is NULL there and `FILTER` doesn't count
it: January is neither a pass nor a fail, which is what the statement asks. `june_users` is then
`MAX(users) FILTER (WHERE month = DATE '2025-06-01')`.

With exactly six months you can also skip the window function: one
`COUNT(DISTINCT user_id) FILTER (WHERE …)` column per month (an empty month gives 0 by itself),
then `WHERE feb > jan AND mar > feb AND …`. It's fine for a fixed window; the grid version keeps
working when the window grows to twelve or twenty-four months.

## Common mistakes

- **LAG over only the months that exist.** Without the grid, a feature with 2, 3, 4, (nothing),
  5, 6 users compares May's 5 with March's 4 and looks like it grew. Nobody used it in April, so
  it didn't. The same mistake lets through a feature nobody used in
  June, or one used only in June.
- **`>=` instead of `>`.** A flat month (3 users, then 3 again) is not growth.
- **Counting uses.** `COUNT(*)` counts uses, so three users who use a feature more each month look
  like a growing audience, and one enthusiastic user in January can hide real growth.
- **Comparing January with 0.** `COALESCE(LAG(users), 0)` makes January compete with an invented
  December of 0. A feature with nobody in January then fails (0 is not greater than 0), though the
  statement says it qualifies if February onwards grew.
- **LAG without `PARTITION BY feature`.** The first month of each feature is compared with the
  last month of the feature sorted before it.
- **`BETWEEN '2025-01-01' AND '2025-06-30'` on a timestamp.** The upper bound is midnight at the
  start of 30 June, so the rest of that day is lost. Use `>= '2025-01-01' AND < '2025-07-01'`.

## In an interview

Say early that "every month" needs the months with no data: aggregates only produce rows for
groups that exist, so a calendar (or `generate_series`) plus a `LEFT JOIN` is the standard way to
make zeros visible. Then say how the first month is treated, because "no previous month" is a
NULL that every comparison has to handle on purpose.
