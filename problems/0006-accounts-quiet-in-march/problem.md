---
id: 6
slug: accounts-quiet-in-march
title: Accounts with no activity in March
difficulty: easy
categories: [anti-joins, nulls]
domain: finance
ordered: false
hints:
  - "You are looking for accounts for which no matching row exists. Phrase the test as 'there is no March 2025 transaction for this account' rather than excluding a list of busy ids: some transactions have no account, and one blank in such a list makes the exclusion match nothing."
  - "`posted_at` has a time of day. A transaction at 18:30 on 31 March is in March; one at exactly midnight on 1 April is not. Compare from the start of 1 March up to, but not including, the start of 1 April."
  - NOT EXISTS (SELECT 1 FROM transactions t WHERE t.account_id = a.account_id AND t.posted_at >= '2025-03-01' AND t.posted_at < '2025-04-01')
added: 2026-12-06
---

Quillfield Bank's operations team reviews quiet accounts every month. For the March 2025 review
they need every account that had **no transactions at all during March 2025**.

March 2025 runs from 00:00:00 on 1 March 2025 up to, but not including, 00:00:00 on 1 April 2025
(`posted_at` is a UTC timestamp with a time of day). Some transactions have no account yet
(`account_id` is NULL): payments the bank couldn't match. They belong to no account.

List the accounts with no transaction in that period. Activity in any other month, including
March of another year, doesn't matter. For example, an account with a transaction on 28 February
and another on 1 April at 18:00 is quiet, and so is an account with no transactions ever; an
account with one transaction at 21:47 on 31 March is not.

| Column | Meaning |
|---|---|
| `account_id` | the quiet account |
| `account_type` | its type: `current`, `savings` or `credit_card` |

One row per quiet account; if every account was active, no rows. Row order doesn't matter.
