## Approach

Three steps, each a CTE.

1. **A balance after every transaction.** Give each transaction a signed change (`delta`: the
   amount for a credit, minus the amount for a debit) and keep a running total per account,
   starting from the opening balance:

   ```sql
   a.opening_balance + SUM(s.delta) OVER (PARTITION BY t.account_id ORDER BY t.posted_at, t.txn_id) AS balance
   ```

   The inner join to `accounts` drops the unmatched rows, which have no account.

2. **Where spells start.** The balance *before* a transaction is the balance after it minus its
   own change, so no `LAG` is needed. A spell starts where that is `0.00` or more and the balance
   after is below zero:

   ```sql
   COUNT(*) FILTER (WHERE balance - delta >= 0 AND balance < 0) AS times_overdrawn
   ```

   For an account's first transaction, `balance - delta` is the opening balance, which is what
   the statement asks for.

3. **The first negative transaction and the lowest balance.** `DISTINCT ON (account_id)` over
   the negative rows, in posting order, picks the first one; `MIN(balance)` per account is the
   lowest. Accounts with no negative row have no first negative transaction, so joining the two
   leaves them out.

If you prefer `LAG`, give it the opening balance as its default:
`LAG(balance, 1, opening_balance)`.

## Common mistakes

- **No `ORDER BY` in the window.** `SUM(…) OVER (PARTITION BY account_id)` gives every row the
  account's final balance, so an account that dipped and recovered looks fine, and one that ends
  overdrawn looks overdrawn on every row.
- **`ORDER BY posted_at` alone.** With an `ORDER BY`, the default frame is
  `RANGE UNBOUNDED PRECEDING AND CURRENT ROW`, which treats rows with the same `posted_at` as one
  step: each gets the total after the whole group. A debit just ahead of a credit in the same
  batch overdraws the account for a moment, and that disappears. Adding `txn_id` to the
  `ORDER BY` makes every row its own step (so would `ROWS`, but only with a unique order).
- **Leaving out the opening balance.** Every account then starts at zero, so the first debit
  always looks like an overdraft.
- **Backwards signs.** Adding debits and subtracting credits treats the balance as an amount
  owed; deposits then push the account below zero.
- **Counting negative transactions.** Three debits in a row while overdrawn are one spell, not
  three. Count only the transactions that cross from `0.00` or above to below zero.
- **A plain `LAG(balance)`.** It's NULL on an account's first transaction, and `NULL >= 0` isn't
  true, so a spell that starts with the very first transaction goes uncounted.

## In an interview

Say out loud how you order transactions that share a timestamp, and why it matters: real
ledgers post batches at the same moment, and the bank's own sequence number is usually the
tie-breaker. Mention too that a bank would normally compare the balance with the account's
overdraft limit rather than with zero.
