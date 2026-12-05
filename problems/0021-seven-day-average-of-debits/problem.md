---
id: 21
slug: seven-day-average-of-debits
title: Seven-day average of outgoing payments
difficulty: medium
categories: [running-totals, window-functions, dates]
domain: finance
ordered: true
hints:
  - Work out one total per calendar day first, then average those totals. A day with no debits still needs a row, with a total of 0. Where can a row for every day come from?
  - "Each average looks back six days, so 1 March needs the totals from 23 February onwards. Build the daily totals from 23 February, average them, and only then keep March."
  - AVG(debit_total) OVER (ORDER BY day ROWS BETWEEN 6 PRECEDING AND CURRENT ROW), over a calendar made with generate_series and LEFT JOINed to the debits.
added: 2026-12-06
---

Quillfield Bank's treasury desk watches how much money leaves the bank each day. Daily totals
jump around (rent and salaries go out at month end, weekends are quiet), so the desk charts a
**seven-day moving average** instead. They want the figures for March 2025.

Money leaving the bank is every transaction with `direction = 'debit'`, across all accounts.
Credits are money coming in and don't count. A day's **debit total** is the sum of `amount` over
the debits posted on that UTC calendar day (`posted_at` has a time of day). A day with no debits
at all has a debit total of `0`.

A day's **seven-day average** is the average of the debit totals of that day and the six
calendar days before it: always seven days, quiet days included as `0`. The window reaches back
before March where it has to: the average for 1 March covers 23 February to 1 March.

Return one row for **every day from 1 March 2025 to 31 March 2025**, 31 rows, including days with
no debits.

**Output columns**, in this order:

| Column | Meaning |
|---|---|
| `day` | the calendar day, as a `date` (not a timestamp) |
| `debit_total` | that day's debit total, `ROUND(…, 2)` |
| `avg_7_day` | the seven-day average ending on that day, `ROUND(…, 2)` |

Order the rows by `day` ascending.
