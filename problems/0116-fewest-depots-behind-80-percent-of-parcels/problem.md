---
id: 116
slug: fewest-depots-behind-80-percent-of-parcels
title: The fewest depots behind 80% of parcels
difficulty: medium
categories: [running-totals, window-functions, aggregation, ctes]
domain: logistics
ordered: true
hints:
  - "First get one number per depot per week. Then ask: if you add depots one at a time, which order reaches 80% with the fewest of them?"
  - "Take each week's depots from the largest down, keeping a running total and a count of how many you have taken. The depot you want is the first one whose running total is at least 80% of the week's total. Depots with equal volumes must still be added one at a time."
  - "SUM(parcels) OVER (PARTITION BY week_start ORDER BY parcels DESC, depot_id) is the running total. Among the rows where it is at least 0.8 of the week's total, the smallest running total and the smallest position are the answer."
added: 2026-12-22
---

Tarnway Logistics is planning where to put extra staff. If a few depots handle most of the parcels,
the help can go there; if the work is spread out, it can't. Operations wants to see how that changes
from week to week.

`depot_daily_volumes` has one row per depot per day it handled parcels. A depot has no row for a day
it was closed. Weeks run Monday to Sunday.

For each week, find the smallest number of depots that together handled **at least 80%** of that
week's parcels, and the share those depots handled. For example, in a week where four depots handled
500, 250, 150 and 100 parcels, the largest two cover 75% and the largest three cover 90%, so three
depots are needed and they cover 90.0.

| Column | Meaning |
|---|---|
| `week_start` | the Monday the week starts on, as a date |
| `parcels` | all parcels handled that week |
| `depots_needed` | the smallest number of depots that together handled at least 80% of them |
| `covered_pct` | the largest share of the week's parcels that this many depots handled, as a percentage rounded to 1 decimal place |

Test the 80% on the exact share, before any rounding. One row per week with at least one row in the
table. Order by `week_start`, earliest first.
