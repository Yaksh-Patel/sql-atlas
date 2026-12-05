## Approach

This is conditional aggregation: one `GROUP BY account_id`, and a separate sum for each column,
each looking at only the rows it cares about. The `ELSE 0` is what keeps a one-sided account at
0 instead of NULL, and flipping the sign of debits gives the net in a single pass:

```sql
SUM(CASE WHEN direction = 'credit' THEN amount ELSE 0 END)       AS total_credits,
SUM(CASE WHEN direction = 'credit' THEN amount ELSE -amount END) AS net_flow
```

`WHERE account_id IS NOT NULL` drops the unmatched payments before grouping. With `FILTER`
instead of `CASE`, wrap each sum in `COALESCE(…, 0)`, including the two sums inside the net.

## Common mistakes

- **`CASE` without `ELSE 0`.** The other direction becomes NULL, `SUM` ignores NULLs, and a sum
  over nothing but NULLs is NULL, not 0. A credits-only account shows NULL debits.
- **`COALESCE` on the totals but not in the net.** `NULL - 500` is NULL, so the net is lost for
  exactly the accounts the `COALESCE` was meant to fix.
- **`SUM(amount)` for the net.** Amounts are all positive here, so that adds the debits. The
  sign has to come from `direction`.
- **Negative debits.** Signing debits in their own column gets the net right but shows money out
  as a negative total; the statement asks for a positive number.
- **`COUNT(CASE …)`.** That counts the transactions in each direction rather than adding up
  their amounts.
- **No filter on `account_id`.** `GROUP BY` puts all the unmatched payments into one group with
  a NULL account, an extra row.

## In an interview

Mention that `SUM` over no rows, or over only NULLs, returns NULL, while `COUNT` returns 0. It is
why `ELSE 0` or `COALESCE` matters in every pivot, and interviewers like to add an account with
only one kind of transaction to check it.
