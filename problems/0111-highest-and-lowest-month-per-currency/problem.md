---
id: 111
slug: highest-and-lowest-month-per-currency
title: Each currency's highest and lowest month
difficulty: medium
categories: [ranking, window-functions, pivoting, dates]
domain: finance
ordered: false
hints:
  - "Each currency needs two days picked out of its history: the one with the highest `open_rate` and the one with the lowest. Each is its own sort, and each sort needs the date as a second key, earliest first, so that equal rates always give the same day."
  - "Number each currency's days twice: once from the highest rate down, once from the lowest rate up, with the earlier date first among equal rates both times (sorting the lowest rate is not the highest sort turned upside down). Keep the days numbered 1 in either list and fold them into one row per currency. The month label has to carry the year, or May 2023 and May 2024 read the same."
  - "ROW_NUMBER() OVER (PARTITION BY currency ORDER BY open_rate, rate_date) AS low_rank, then MAX(TO_CHAR(rate_date, 'Mon-YYYY')) FILTER (WHERE low_rank = 1) AS low_month, and the same for the highest with open_rate DESC."
added: 2026-12-14
---

Quillfield Bank's treasury desk is writing a short history of each foreign currency it trades:
the months in which it opened at its highest and its lowest rate.

`fx_rates` has one row per currency per business day (none on weekends and holidays), and
`open_rate` is the rate at the start of that day.

For each currency, over its whole history, find the day with the highest `open_rate` and the day
with the lowest. When several days share the highest rate, the earliest of them counts, and the
same goes for the lowest. A month is written as text: the first three letters of its English
name with a capital first letter, a hyphen and the four-digit year, as in `Sep-2024`. The highest
and lowest days can fall in the same month. For example, if CHF opened at 0.9480 on 12 March 2024
and again on 3 October 2023 and never higher, its `high_month` is `Oct-2023` and its `high_rate`
0.9480.

| Column | Meaning |
|---|---|
| `currency` | the currency code |
| `high_month` | the month of the earliest day with the highest `open_rate`, as text (`Oct-2023`) |
| `high_rate` | that highest `open_rate` |
| `low_month` | the month of the earliest day with the lowest `open_rate`, as text |
| `low_rate` | that lowest `open_rate` |

One row per currency in `fx_rates`. Row order doesn't matter.
