---
id: 67
slug: card-spend-share-by-category
title: Each category's share of card spend
difficulty: easy
categories: [window-functions, aggregation]
domain: finance
ordered: true
hints:
  - "First keep only October's card purchases and total them per category. Then each category needs the grand total of those totals next to it, without collapsing the rows."
  - "A window function with an empty window sees every row of the grouped result, so it can add up the per-category totals. Round only the final percentage."
  - "ROUND(100 * SUM(amount) / SUM(SUM(amount)) OVER (), 1): the inner SUM is the group's total, the outer one adds up all the groups."
added: 2026-12-10
---

Quillfield Bank's statement is getting a "where your money went" chart. First the product team
wants the bank-wide version for October 2025: card spend per merchant category, and its share
of all card spend.

A **card purchase** is a `debit` with a `merchant_category`. Card refunds (`credit`s with a
category) are ignored: they neither add to spend nor reduce it. Rows with no category
(transfers, direct debits, salaries) are not card spend. October runs from 00:00 on 1 October
2025 up to, but not including, 00:00 on 1 November 2025.

For each category, give its October card spend and its share of all October card spend. For
example, 120.00 of groceries out of 480.00 of card purchases in all is a share of 25.0.

| Column | Meaning |
|---|---|
| `merchant_category` | the category |
| `spend` | the total `amount` of its October card purchases |
| `share_pct` | `spend` as a percentage of all October card purchases, rounded to 1 decimal place |

Each share is rounded on its own, so the shares need not add up to exactly 100. One row per
category with at least one October card purchase. Order by `spend`, highest first, then by
`merchant_category` alphabetically.
