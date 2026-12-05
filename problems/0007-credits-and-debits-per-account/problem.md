---
id: 7
slug: credits-and-debits-per-account
title: Credits, debits and net flow per account
difficulty: easy
categories: [case-when, pivoting, aggregation]
domain: finance
ordered: false
hints:
  - One row per account means one GROUP BY account_id. The credit and debit totals are two different sums over the same group.
  - Make each sum look at only one direction, with CASE inside SUM (or FILTER). What should a sum over no matching rows give?
  - SUM(CASE WHEN direction = 'credit' THEN amount ELSE 0 END), and the same for debits.
added: 2026-12-06
---

Quillfield Bank's monthly statement summary shows, for each account, how much money came in,
how much went out, and the difference.

Every row in `transactions` is either a `credit` (money into the account) or a `debit` (money out
of it); `amount` is always positive, and `direction` says which way it went. Some transactions
have no account yet (`account_id` is NULL): payments the bank couldn't match. They belong to no
account and must be left out.

For each account that has at least one transaction, report its total credits, its total debits,
and its **net flow**: total credits minus total debits.

**Output columns**, in this order:

| Column | Meaning |
|---|---|
| `account_id` | the account |
| `total_credits` | sum of `amount` over its credits, or `0` if it has none |
| `total_debits` | sum of `amount` over its debits, as a positive number, or `0` if it has none |
| `net_flow` | `total_credits - total_debits` (negative when more went out than came in) |

None of the three totals may be NULL. Return one row per account. Row order doesn't matter.
