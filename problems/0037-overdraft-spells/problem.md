---
id: 37
slug: overdraft-spells
title: Spells in overdraft
difficulty: hard
categories: [running-totals, window-functions, ctes]
domain: finance
ordered: true
hints:
  - Turn each transaction into a signed change (credits add, debits subtract), then keep a running total per account on top of its opening balance. Which ORDER BY makes that total change one transaction at a time, even when two share a posted_at?
  - A spell starts on a transaction whose balance after is below zero while the balance before it was not. The balance before a transaction is its balance after minus its own change, and for an account's first transaction that is the opening balance.
  - "opening_balance + SUM(delta) OVER (PARTITION BY account_id ORDER BY posted_at, txn_id), then count the rows where balance - delta >= 0 AND balance < 0."
added: 2026-12-06
---

Quillfield Bank's credit risk team wants to know which accounts have been overdrawn, how deep
they went and how often it happened.

Each account starts at its `opening_balance` (never negative), which is its balance before its
first transaction in `transactions`. Every transaction then changes the balance: a `credit` adds
its `amount` and a `debit` subtracts it. Transactions with no account (`account_id` is NULL) are
payments the bank couldn't match; they belong to no account and are left out. Every other
`account_id` has a row in `accounts`.

Transactions apply one at a time in **posting order**: by `posted_at`, and for transactions with
the same `posted_at`, by `txn_id` ascending. A balance after each transaction counts, even in
the middle of a group posted at the same moment. `txn_id` is not otherwise in posting order: late
postings get a later id but an earlier, backdated `posted_at`.

An account is **overdrawn** while its balance is below `0.00`; a balance of exactly `0.00` is
not overdrawn. A **spell** in overdraft starts with a transaction that takes the balance from
`0.00` or above to below zero, and lasts until the balance is back at `0.00` or above.

For every account that was overdrawn at least once, report when it first went below zero, the
lowest balance it reached, and how many separate spells it had. Accounts that were never
overdrawn, including accounts with no transactions, are left out.

**Output columns**, in this order:

| Column | Meaning |
|---|---|
| `account_id` | the account |
| `first_negative_at` | `posted_at` of the first transaction, in posting order, that left the balance below zero (a `timestamp`) |
| `first_negative_txn_id` | that transaction's `txn_id` |
| `lowest_balance` | the lowest balance after any of the account's transactions, exact to the cent (e.g. `-80.50`) |
| `times_overdrawn` | the number of separate spells in overdraft (an integer) |

Return one row per overdrawn account, ordered by `account_id` ascending.
