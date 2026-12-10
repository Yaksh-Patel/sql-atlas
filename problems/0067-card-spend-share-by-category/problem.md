---
id: 67
slug: card-spend-share-by-category
title: Each category's share of card spend
difficulty: easy
categories: [window-functions, aggregation]
domain: finance
ordered: true
hints:
  - First total the card purchases per category, with the purchase rules in WHERE. Then each category needs the grand total of those totals next to it, without collapsing the rows.
  - A window function with an empty OVER () sees every row of the result after GROUP BY, so it can sum the per-category totals.
  - "ROUND(100 * SUM(amount) / SUM(SUM(amount)) OVER (), 1): the inner SUM is the group's total, the outer one adds up all the groups."
added: 2026-12-10
---

Quillfield Bank's monthly statement is getting a "where your money went" chart. Before it ships,
the product team wants the bank-wide version for **October 2025**: how much was spent on cards in
each merchant category, and what share of all card spend that is.

Every row in `transactions` is a posted transaction. A card payment made at a merchant has a
`merchant_category` (such as `groceries` or `travel`); everything else (transfers, direct debits,
salaries, repayments) has a NULL `merchant_category`.

- A **card purchase** is a row with `direction` = `debit` and a non-NULL `merchant_category`.
- A card **refund** is a `credit` with a merchant category. Refunds are **ignored**: they don't
  count as spend, and they don't reduce it either.
- Rows without a merchant category are not card spend, whatever their direction.
- October 2025 runs from `2025-10-01 00:00:00` up to, but not including, `2025-11-01 00:00:00`:
  the whole of 31 October counts.

**Output columns**, in this order:

| Column | Meaning |
|---|---|
| `merchant_category` | the category |
| `spend` | the total `amount` of the category's card purchases in October 2025 |
| `share_pct` | `spend` as a percentage of the total of **all** card purchases in October 2025, rounded to 1 decimal place (`ROUND(…, 1)`), so `23.4` means 23.4 % |

Round only the final percentage; because each share is rounded on its own, the shares need not
add up to exactly 100. Return one row per category with at least one card purchase in October
2025, ordered by `spend` descending, then by `merchant_category` ascending (`ORDER BY spend DESC,
merchant_category`).
