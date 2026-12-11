---
id: 37
slug: overdraft-spells
title: Spells in overdraft
difficulty: hard
categories: [running-totals, window-functions, ctes]
domain: finance
ordered: true
hints:
  - Turn each transaction into a signed change (credits add, debits subtract), then keep a running total per account on top of its opening balance. Make sure the total moves one transaction at a time, even when two share a `posted_at`.
  - A spell starts on a transaction whose balance after is below zero while the balance before it was not. The balance before is the balance after minus the transaction's own change; for an account's first transaction, that is the opening balance.
  - "`opening_balance + SUM(delta) OVER (PARTITION BY account_id ORDER BY posted_at, txn_id)`, then count the rows where `balance - delta >= 0 AND balance < 0`."
added: 2026-12-06
---

Quillfield Bank's credit risk team wants to know which accounts have been overdrawn, how deep
they went and how often it happened.

Each account's balance starts at its `opening_balance` (never negative). A `credit` adds its
`amount` and a `debit` subtracts it. Transactions with no `account_id` are payments the bank
couldn't match: they belong to no account. Every other `account_id` is in `accounts`.

Transactions apply one at a time in **posting order**: by `posted_at`, then by `txn_id`, lowest
first, when they share a `posted_at`. The balance after every single transaction counts, even
inside a group posted at the same moment. Late postings get a later `txn_id` but an earlier,
backdated `posted_at`.

An account is **overdrawn** while its balance is below 0.00; exactly 0.00 is not overdrawn. A
**spell** starts with a transaction that takes the balance from 0.00 or above to below zero, and
lasts until the balance is back at 0.00 or above.

For example, an account opens at 250.00, then in posting order has debits of 180.00 and 95.50, a
credit of 1,215.00, debits of 1,250.00 and 20.00, and a credit of 300.00. Its balances are 70.00,
-25.50, 1,189.50, -60.50, -80.50 and 219.50: two spells, first below zero at the 95.50 debit,
lowest balance -80.50.

Report each overdrawn account's first dip, lowest balance and number of spells.

| Column | Meaning |
|---|---|
| `account_id` | the account |
| `first_negative_at` | the `posted_at` of the first transaction, in posting order, that left it below zero (a timestamp) |
| `first_negative_txn_id` | that transaction's `txn_id` |
| `lowest_balance` | the lowest balance after any of its transactions, exact to the cent |
| `times_overdrawn` | the number of separate spells |

One row per account that was overdrawn at least once. Order by `account_id`, lowest first.
