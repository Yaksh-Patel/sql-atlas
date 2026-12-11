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
  - Each half gets its own split into four, sorted from the biggest spender down, with `customer_id` to settle equal spend. Postgres has a window function that deals rows into a given number of groups exactly as described, and two window functions in one select list can each sort their own way.
  - "`NTILE(4) OVER (ORDER BY h1_spend DESC, customer_id)`, over only the customers with spend in both halves; then keep the rows where the two quartiles differ."
added: 2026-12-06
---

Quillfield Bank's card team sorts its credit-card customers into four spending bands every six
months. They want to know who changed band between the first and the second half of 2025.

A customer's **card spend** in a half is the total `amount` of the `debit` transactions on their
`credit_card` accounts, all their cards added together. Credits (repayments, refunds) and other
account types are ignored. The first half (H1) runs from 1 January to 30 June 2025 and the
second (H2) from 1 July to 31 December 2025, whole days included; nothing outside 2025 counts.

Only customers with card spend in **both** halves take part. The others are left out entirely
and don't affect anyone's quartile.

In each half separately, sort the taking-part customers by that half's spend, highest first,
then by `customer_id`, lowest first. Deal them in that order into quartiles 1 to 4 whose sizes
differ by at most one, the bigger ones first. So quartile 1 holds the biggest spenders; ten
customers make quartiles of 3, 3, 2 and 2, and three customers fill quartiles 1, 2 and 3 with
one each. For example, a customer in quartile 3 in H1 and quartile 1 in H2 has moved up 2
places.

List the customers whose quartile changed.

| Column | Meaning |
|---|---|
| `customer_id` | the customer |
| `h1_quartile` | their quartile in H1, 1 to 4 |
| `h2_quartile` | their quartile in H2, 1 to 4 |
| `places_moved` | their H1 quartile minus their H2 quartile: positive when they moved up towards quartile 1, negative when they moved down |

One row per customer whose quartile changed; the answer can be empty. Row order doesn't matter.
