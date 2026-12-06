---
id: 51
slug: card-spend-quartile-movers
title: Customers who changed card spend quartile
difficulty: medium
categories: [window-functions, ranking, ctes]
domain: finance
ordered: false
hints:
  - Start with one row per customer holding two numbers, their card spend in each half of 2025. Which customers have to be removed, and must that happen before or after the quartiles are worked out?
  - Each half gets its own NTILE(4), sorted from the biggest spender down, with customer_id to settle equal spend. Two window functions in the same SELECT can sort differently.
  - "NTILE(4) OVER (ORDER BY h1_spend DESC, customer_id), over only the customers with spend in both halves; then keep the rows where the two quartiles differ."
added: 2026-12-06
---

Quillfield Bank's card team sorts its credit-card customers into four spending bands every six
months. They want to know who changed band between the first and the second half of 2025.

A customer's **card spend** in a half is the total `amount` of the debits (purchases) posted to
their `credit_card` accounts in that half. A customer can have more than one card; their cards
are added together. Credits on a card (repayments, and refunds of earlier purchases) don't
reduce spend and are ignored, and so is everything on `current` and `savings` accounts. The
first half (H1) is 1 January to 30 June 2025 and the second half (H2) is 1 July to 31 December
2025, whole days included; anything posted outside 2025 doesn't count.

Only customers with card spend in **both** halves take part. A customer who spent in one half
only is left out entirely: they are not in the answer, and they don't count towards anyone
else's quartile.

In each half separately, sort the taking-part customers by that half's spend, **highest
first**, breaking ties by `customer_id` (lower id first), and split them into quartiles the way
`NTILE(4)` does: four groups, numbered 1 to 4 in that order, whose sizes differ by at most one,
with the bigger groups first. Ten customers make quartiles of 3, 3, 2 and 2; three customers
make quartiles 1, 2 and 3 of one customer each. **Quartile 1 is the biggest spenders.**

Return the customers whose quartile in H2 differs from their quartile in H1.

**Output columns**, in this order:

| Column | Meaning |
|---|---|
| `customer_id` | the customer |
| `h1_quartile` | their quartile in H1, an integer from 1 to 4 |
| `h2_quartile` | their quartile in H2, an integer from 1 to 4 |
| `places_moved` | `h1_quartile - h2_quartile`: positive when they moved up towards quartile 1, negative when they moved down |

One row per customer who changed quartile; customers whose quartile stayed the same are left
out. The answer can be empty. Row order doesn't matter.
