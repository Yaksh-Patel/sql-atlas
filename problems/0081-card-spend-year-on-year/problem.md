---
id: 81
slug: card-spend-year-on-year
title: Card spend against the same month last year
difficulty: medium
categories: [dates, lag-lead, window-functions, self-joins]
domain: finance
ordered: true
hints:
  - "Total the card purchases per calendar month first, with the month as a date. Then every 2025 month needs the total of the same month in 2024, and that month may have no row at all."
  - "Counting twelve rows back is twelve months back only if every month has a row. Matching each month to the month exactly one year earlier doesn't depend on the gaps, and the match has to keep the months that had nothing last year. Show 0 for those, but don't divide by that 0."
  - "LEFT JOIN monthly prev ON prev.month = (cur.month - interval '1 year')::date. Show COALESCE(prev.spend, 0), but divide by prev.spend itself (or NULLIF(…, 0)), so an empty month gives a NULL growth instead of a division by zero."
added: 2026-12-10
---

Quillfield Bank's card team is writing its 2025 review. For every month of 2025 they want card
spend next to the same month of 2024, and how much it grew.

A **card purchase** is a `debit` with a `merchant_category`. Card refunds (`credit`s with a
category) are ignored: they neither add to spend nor reduce it. Rows with no category are never
card spend. A purchase belongs to the calendar month of its `posted_at` (UTC), from 00:00 on the
first day up to, but not including, 00:00 on the first day of the next month. A month's
**spend** is the total `amount` of its card purchases. Every amount is more than 0. The data
covers 2023 to 2025, and some months have no card purchases.

Compare each 2025 month only with the same month of 2024, never 2023. For example, if March 2025
has 250.00 of spend and March 2024 had 200.00, growth is 25.0; if April 2025 has 300.00 and April
2024 had no card purchases, last year's spend is 0 and growth is blank.

| Column | Meaning |
|---|---|
| `month` | the first day of the 2025 month, as a date, not a timestamp (`2025-03-01`) |
| `spend` | that month's card spend |
| `spend_year_before` | the card spend in the same month of 2024; 0 if it had none |
| `growth_pct` | `spend` minus `spend_year_before`, as a percentage of `spend_year_before`, rounded to 1 decimal place (negative for a fall); blank (NULL) when `spend_year_before` is 0 |

One row per month of 2025 with at least one card purchase, even when the same month of 2024 had
none. Order by `month`, earliest first.
