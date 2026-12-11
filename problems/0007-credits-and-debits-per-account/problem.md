---
id: 7
slug: credits-and-debits-per-account
title: Credits, debits and net flow per account
difficulty: easy
categories: [case-when, pivoting, aggregation]
domain: finance
ordered: false
hints:
  - One row per account means grouping by account. The credit and debit totals are two different sums over the same group, each looking at only one direction.
  - "A sum over no matching rows (or over nothing but blanks) comes out NULL, not 0. An account with only credits must still show 0 debits and a real net flow."
  - SUM(CASE WHEN direction = 'credit' THEN amount ELSE 0 END), and the same for debits.
added: 2026-12-06
---

Quillfield Bank's monthly statement summary shows, for each account, how much money came in, how
much went out, and the difference.

Each row in `transactions` is a `credit` (money in) or a `debit` (money out); `amount` is always
positive, and `direction` says which way it went. Some transactions have no account yet
(`account_id` is NULL): payments the bank couldn't match. They belong to no account.

For each account with at least one transaction, report its total credits, its total debits and
its **net flow**: total credits minus total debits. For example, an account with a single debit
of 12.00 shows credits 0, debits 12.00 and a net flow of -12.00.

| Column | Meaning |
|---|---|
| `account_id` | the account |
| `total_credits` | sum of its credit amounts; 0 if it has none |
| `total_debits` | sum of its debit amounts, as a positive number; 0 if it has none |
| `net_flow` | total credits minus total debits; negative when more went out than came in |

None of the three totals is ever blank (NULL). One row per account. Row order doesn't matter.
