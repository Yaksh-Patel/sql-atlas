---
id: 108
slug: trailing-seven-day-spend-per-campaign
title: Trailing seven-day spend per campaign
difficulty: medium
categories: [window-functions, running-totals, dates]
domain: marketing
ordered: true
hints:
  - "Each row's total uses only its own campaign's rows, and only those dated from six days before the row's date up to the row's date. Because quiet days have no row, there can be anything from one to seven rows in that stretch."
  - "A window frame can be counted in rows or measured in values of the column it is ordered by. Counting seven rows only works when every day has a row; here the frame has to cover a span of dates, however many rows fall inside it."
  - "SUM(amount) OVER (PARTITION BY campaign_id ORDER BY spend_date RANGE BETWEEN INTERVAL '6 days' PRECEDING AND CURRENT ROW): a RANGE frame keeps the rows whose date is within six days of the current one."
added: 2026-12-13
---

Brightfern's marketing team checks how fast each ad campaign is using its budget by its
**trailing seven-day spend**: on each day a campaign spent, how much has it spent over the past
week? Campaigns that spend in bursts are the ones to catch early.

`daily_spend` has a row for a campaign only on days it spent something; a date with no row is a
day it spent nothing. A campaign can go quiet for a day or for weeks.

For each row of `daily_spend`, return the campaign's total spend over the seven calendar days
ending on that row's date: that date and the six dates before it, counting only that campaign's
spend. For example, a campaign that spent 200.00 on 1 May, 300.00 on 4 May, 150.00 on 7 May and
100.00 on 8 May has a seven-day spend of 650.00 on 7 May (1 to 7 May) and 550.00 on 8 May (2 to
8 May: the 1 May spend has dropped out).

| Column | Meaning |
|---|---|
| `campaign_id` | the campaign |
| `spend_date` | the day, as a date |
| `amount` | that day's spend |
| `spend_7d` | the campaign's total spend from six days before `spend_date` up to `spend_date`, both days included |

One row per row of `daily_spend`. Order by `campaign_id`, then by `spend_date`, earliest first.
