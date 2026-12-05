---
id: 6
slug: accounts-quiet-in-march
title: Accounts with no activity in March
difficulty: easy
categories: [anti-joins, nulls]
domain: finance
ordered: false
hints:
  - You are looking for accounts for which a matching row does not exist. NOT EXISTS says that directly.
  - posted_at has a time of day. A transaction at 18:30 on 31 March is still in March; one at midnight on 1 April is not.
  - NOT EXISTS (SELECT 1 FROM transactions t WHERE t.account_id = a.account_id AND t.posted_at >= '2025-03-01' AND t.posted_at < '2025-04-01')
added: 2026-12-06
---

Quillfield Bank's operations team reviews quiet accounts every month. For the March 2025 review
they need every account that had **no transactions at all during March 2025**.

"During March 2025" means any time from the start of 1 March 2025 to the end of 31 March 2025
(`posted_at` is a UTC timestamp, with a time of day). Transactions before or after March don't
matter: an account that was busy in February but silent in March is quiet, and so is an account
with no transactions ever.

Some transactions have no account yet (`account_id` is NULL): payments the bank received with a
reference it couldn't match. They belong to no account.

**Output columns**, in this order:

| Column | Meaning |
|---|---|
| `account_id` | the quiet account |
| `account_type` | its type: `current`, `savings` or `credit_card` |

Return one row per quiet account. Row order doesn't matter.
