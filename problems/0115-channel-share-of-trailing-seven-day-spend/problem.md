---
id: 115
slug: channel-share-of-trailing-seven-day-spend
title: Each channel's share of trailing seven-day spend
difficulty: medium
categories: [window-functions, running-totals, joins, dates]
domain: marketing
ordered: true
hints:
  - "The answer has a row for every channel on every one of the ten days, but the spend table only has rows for days when money went out. Build the list of days and channels first, then bring the spend to it."
  - "Work out each channel's seven-day total for each day, with 0 where nothing falls in the seven days. The window for 1 June needs spend from late May, so don't cut the spend down to June too early. Then compare each total with the day's total over all channels."
  - "With one row per day and channel: ROUND(100 * spend_7d / NULLIF(SUM(spend_7d) OVER (PARTITION BY day), 0), 1). The window adds up the day's channels, and NULLIF turns a zero total into NULL."
added: 2026-12-22
---

Brightfern's marketing team wants a chart of how its ad money is split between channels. Single
days jump around too much, so each day on the chart looks back over a week.

`campaigns` gives each campaign's `channel`; several campaigns can share one. `daily_spend` has a
row for a campaign only on days it spent something.

For every day from 1 to 10 June 2025 and every channel in `campaigns`, return the channel's
**seven-day spend** and its share of all channels' seven-day spend. The seven days are the day
itself and the six dates before it, so early June also counts spend from late May. For example, if
from 28 May to 3 June search spent 300.00, social 150.00 and email 50.00, then email's share on
3 June is 10.0, even if all its spend was on 28 May.

| Column | Meaning |
|---|---|
| `day` | the day, as a date |
| `channel` | the channel |
| `spend_7d` | the channel's total spend over the seven days; 0 if it spent nothing |
| `share_pct` | `spend_7d` as a percentage of all channels' spend over the same seven days, rounded to 1 decimal place; blank (NULL) if no channel spent anything in them |

One row per day and channel, including channels that never spent anything. Each share is rounded on
its own. Order by `day`, earliest first, then by `channel` alphabetically.
