---
id: 21
slug: seven-day-average-of-debits
title: Seven-day average of outgoing payments
difficulty: medium
categories: [running-totals, window-functions, dates]
domain: finance
ordered: true
hints:
  - Work out one total per calendar day first, then average those totals. A day with no debits still needs a row, with a total of 0, so build a list of every day and attach the debits to it.
  - Each average looks back six days, so 1 March needs the totals from 23 February onwards. Build the daily totals from 23 February, average seven rows at a time (the day and the six before it), and only then keep March.
  - AVG(debit_total) OVER (ORDER BY day ROWS BETWEEN 6 PRECEDING AND CURRENT ROW), over a generate_series calendar from 23 February with the debits left-joined to it.
added: 2026-12-06
---

Quillfield Bank's treasury desk watches how much money leaves the bank each day. Daily totals jump
around (rent and salaries go out at month end, weekends are quiet), so the desk charts a
**seven-day moving average** instead, for March 2025.

Money leaving the bank is every transaction whose `direction` is `debit`, across all accounts,
including debits with no `account_id`; credits don't count. A day's **debit total** is the sum
of `amount` over the debits posted on that UTC calendar day (`posted_at` has a time of day). A day with no debits has a total of 0.

A day's **seven-day average** is the average of the debit totals of that day and the six
calendar days before it: always seven days, quiet days included as 0, reaching back into
February where needed (1 March covers 23 February to 1 March). For example, if the only debit
anywhere near is 700.00 on 10 March, the average is 100.00 on each day from 10 to 16 March and 0
from 17 March.

| Column | Meaning |
|---|---|
| `day` | the calendar day (a date, not a timestamp) |
| `debit_total` | that day's debit total, rounded to 2 decimal places |
| `avg_7_day` | the seven-day average ending on that day, rounded to 2 decimal places |

One row for every day from 1 to 31 March 2025 (31 rows), including days with no debits. Order by
`day`, earliest first.
