---
id: 81
slug: card-spend-year-on-year
title: Card spend against the same month last year
difficulty: medium
categories: [dates, lag-lead, window-functions, self-joins]
domain: finance
ordered: true
hints:
  - Total the card purchases per calendar month first, as a date (date_trunc('month', posted_at)::date). Then every 2025 month needs the total of the same month in 2024, and that month may have no row at all.
  - LAG(spend, 12) counts twelve rows back, which is twelve months back only if every month has a row. Matching each month to the month exactly one year earlier doesn't depend on the gaps, and a LEFT JOIN keeps the months that had nothing last year.
  - "LEFT JOIN monthly prev ON prev.month = (cur.month - interval '1 year')::date. Show COALESCE(prev.spend, 0), but divide by prev.spend itself (or NULLIF(…, 0)), so an empty month gives a NULL growth instead of a division by zero."
added: 2026-12-10
---

Quillfield Bank's card team is writing its 2025 review. For every month of 2025 they want card
spend next to the **same month of 2024**, and how much it grew.

Every row in `transactions` is a posted transaction. A card payment made at a merchant has a
`merchant_category` (such as `groceries` or `travel`); everything else (transfers, direct debits,
salaries, repayments) has a NULL `merchant_category`.

- A **card purchase** is a row with `direction` = `debit` and a non-NULL `merchant_category`.
- A card **refund** (a `credit` with a merchant category) is **ignored**: it neither counts as
  spend nor reduces it. Rows without a merchant category are never card spend.
- A purchase belongs to the calendar month of its `posted_at` (UTC). A month runs from
  `00:00:00` on its first day up to, but not including, the first moment of the next month: a
  purchase at `2024-12-31 23:59:59` is December 2024 spend.
- A month's **spend** is the total `amount` of its card purchases.

The data covers 2023 to 2025, and some months have no card purchases at all.

**Output columns**, in this order:

| Column | Meaning |
|---|---|
| `month` | the first day of the 2025 month, as a `date` (`2025-03-01`, not a timestamp) |
| `spend` | that month's card spend |
| `spend_year_before` | the card spend in the same calendar month of 2024 (March 2024 for March 2025); **0** if that month had no card purchases |
| `growth_pct` | the change as a percentage of last year's spend, `100 * (spend - spend_year_before) / spend_year_before`, rounded to 1 decimal place (`ROUND(…, 1)`): `12.5` means 12.5 % up, `-30.0` means 30 % down. **NULL** when `spend_year_before` is 0 |

Return one row per month of 2025 that has at least one card purchase; a 2025 month without any
gets no row, even if the same month of 2024 had spend. Compare only with 2024: when a month of
2024 had no purchases, the same month of 2023 doesn't stand in for it. Order the rows by `month`
(`ORDER BY month`).
