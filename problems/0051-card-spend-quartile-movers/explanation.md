## Approach

Three steps: each customer's spend in the two halves, the quartiles, then the customers whose
quartile changed.

Joining `transactions` to `accounts` and keeping only debits on `credit_card` accounts in 2025
gives the purchases. Grouping by `customer_id` with a `FILTER` on each sum puts both halves on
one row, and a customer with no purchases in a half gets a NULL there. That NULL is how you
spot the customers who must be left out, and they have to go in the `WHERE` of the query that
computes the quartiles, because `WHERE` runs before window functions do.

Then two window functions in one `SELECT`, each with its own sort:

```sql
NTILE(4) OVER (ORDER BY h1_spend DESC, customer_id) AS h1_quartile,
NTILE(4) OVER (ORDER BY h2_spend DESC, customer_id) AS h2_quartile
```

`DESC` makes quartile 1 the biggest spenders, and `customer_id` settles equal spend. `NTILE`
deals rows out in order, so without the tie-breaker two customers with the same spend on a
quartile boundary land wherever the sort happens to leave them, and the answer can change from
one run to the next. The last step keeps `h1_quartile <> h2_quartile`.

## Common mistakes

- **Ascending order.** `ORDER BY h1_spend` makes quartile 1 the *lowest* spenders, so every
  quartile is mirrored and the sign of `places_moved` flips.
- **No tie-breaker.** `ORDER BY h1_spend DESC` alone gives a different answer depending on the
  order the rows arrive in, whenever equal spend straddles a boundary.
- **Leaving people out too late.** Computing each half's quartiles over everyone who spent in
  that half, and only then joining the halves, ranks customers who aren't in the answer. A big
  one-half spender pushes others down a quartile, and the group sizes are worked out for the
  wrong head count.
- **Counting a missing half as 0.** `COALESCE(h2_spend, 0)` keeps one-half customers in and
  drops them to quartile 4 in their quiet half, so they all appear as movers.
- **One `NTILE` across both halves.** Stacking the two halves into one list and splitting it
  into quartiles without `PARTITION BY half` compares a customer's H1 spend with everyone's H2
  spend. If the whole bank spent more in H2, everyone seems to move up.
- **Quartiles from percentages.** `CEIL(4 * CUME_DIST() OVER (…))` (or the same with
  `ROW_NUMBER() / COUNT(*)`) agrees with `NTILE` only when the head count divides by 4. With
  ten customers it gives groups of 2, 3, 2 and 3 instead of 3, 3, 2 and 2.
- **`BETWEEN '2025-01-01' AND '2025-06-30'`.** `posted_at` is a timestamp, and the bare date
  means midnight at the *start* of 30 June, so almost all of 30 June (and of 31 December) is
  dropped. Use `posted_at < '2025-07-01'`.

## In an interview

Say which way the quartiles count and how ties are broken before writing any SQL: "top
quartile" is ambiguous until someone says whether 1 is high or low, and `NTILE` without a
unique sort order isn't repeatable. It's also worth mentioning that `NTILE` puts the leftover
rows in the first groups, so with uneven counts the top quartile is slightly bigger than the
bottom one.
