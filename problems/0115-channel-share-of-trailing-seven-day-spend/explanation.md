## Approach

Three steps: build the rows the chart needs, total the seven days for each, then turn totals into
shares.

**The grid.** The chart has a point for every channel on every day, but `daily_spend` only has rows
for days when money went out. So start from the ten days crossed with the distinct channels:

```sql
FROM generate_series(date '2025-06-01', date '2025-06-10', interval '1 day') AS g(d)
CROSS JOIN (SELECT DISTINCT channel FROM campaigns) AS c
```

**Seven-day totals.** Left join each day and channel to the spend dated from six days before the
day up to the day, and add it up. The left join keeps a channel with nothing in its seven days, and
`COALESCE` makes its total 0. Because the date test sits in the join, the row for 1 June reaches
back to 26 May by itself.

**Shares.** With one row per day and channel, a window total over the day is the denominator:

```sql
ROUND(100 * spend_7d / NULLIF(SUM(spend_7d) OVER (PARTITION BY day), 0), 1)
```

Both halves of the fraction cover the same seven days. `NULLIF` leaves the share blank when no
channel spent anything.

The window version works too: total the spend per channel and date, fill every date from 26 May to
10 June with 0, and use a seven-row frame. The rows are then one day apart, so
`ROWS BETWEEN 6 PRECEDING AND CURRENT ROW` really is seven days. Only then drop the May rows. (0108
could skip the calendar because it only reported days that had spend. Here the quiet days are part of
the answer.)

## Common mistakes

- **Starting from the spend.** Channels with no spend on a day get no row for it, although their
  spend from earlier in the week still counts. The other channels' shares go wrong too, because
  the day's total is missing that channel.
- **A grid made from the spend table.** Taking the days from `daily_spend` loses a day when nobody
  spent; taking the channels from it loses a channel that never did.
- **Filtering to June first.** With May gone before the totals are made, 1 June covers one day
  instead of seven, and the first six days can all be wrong.
- **An edge off by one.** "The day and the six before it" starts at the day minus 6. Minus 7 is
  eight days.
- **Averaging daily shares.** A day with 10.00 of spend would count as much as a day with 1,000.00.
  Divide one window total by the other.
- **0 and NULL swapped.** A channel that spent nothing while others did has a share of 0. When
  nobody spent there is no share to give, and without `NULLIF` the division fails.
- **Crossing with `campaigns` itself.** A channel with three campaigns appears three times a day.
  Use the distinct channels.

## In an interview

Ask which rows the report must contain before you write any window: "does a channel with no spend
today still get a row?" That decides whether you need a grid. Then say that the look-back needs data
from before the first reported day, so the date filter comes last.
