## Approach

Every row of `daily_spend` stays in the output, with one extra column, so this is a window
function rather than a `GROUP BY`. The window has three parts:

- `PARTITION BY campaign_id`, so each campaign is totalled on its own;
- `ORDER BY spend_date`, so "before" means earlier dates;
- a frame that reaches back six **calendar days**, not six rows:

```sql
SUM(amount) OVER (PARTITION BY campaign_id ORDER BY spend_date
                  RANGE BETWEEN INTERVAL '6 days' PRECEDING AND CURRENT ROW)
```

No calendar table is needed. Quiet days have no row and spent nothing, so leaving them out of
the sum changes nothing; all that matters is which *existing* rows fall within the seven dates.

**Why `RANGE` and not `ROWS`.** A `ROWS` frame counts rows: `ROWS BETWEEN 6 PRECEDING AND CURRENT
ROW` is the current row and the six rows before it, wherever their dates are. That equals seven
days only when the campaign spent every single day. A campaign that spends every other day has
seven rows spanning thirteen days, and one that paused for a month reaches back past the pause.
A `RANGE` frame with an interval offset is measured on the value of the `ORDER BY` column: it
keeps every row whose `spend_date` is between the current date minus 6 days and the current date,
whether that is one row or seven. (0021 builds a calendar first so that rows and days line up;
here the rows stay sparse and the frame does the date arithmetic.)

A self-join gives the same answer: join each row to the same campaign's rows with
`spend_date BETWEEN d.spend_date - 6 AND d.spend_date`, then group and sum. It is easy to read but
does more work, since each row is matched with up to seven others before grouping.

## Common mistakes

- **`ROWS BETWEEN 6 PRECEDING`.** Seven rows, not seven days: wrong whenever the campaign skipped
  a day in the last week, and badly wrong after a long pause.
- **One day too many or too few.** `INTERVAL '7 days' PRECEDING` plus the current day is eight
  days, so a spend exactly a week earlier sneaks in. `INTERVAL '5 days'` is six days. The frame
  includes the current row, so "the day and the six before it" is `6 days`.
- **Leaving out the current day.** A frame ending at `INTERVAL '1 day' PRECEDING` totals the week
  *before* the day, and a campaign's first day gets no total at all.
- **No `PARTITION BY`.** The frame then holds every campaign's rows from those seven dates, so
  campaigns running at the same time bleed into each other's totals. A self-join that matches
  the dates but not the `campaign_id` makes the same mistake.
- **No frame clause.** With `ORDER BY` in the window, the default frame is `RANGE BETWEEN
  UNBOUNDED PRECEDING AND CURRENT ROW`: a running total since the campaign's first day.
- **Calendar weeks.** Partitioning by `date_trunc('week', spend_date)` gives Monday-to-Sunday
  totals. A Tuesday's trailing week runs from the previous Wednesday, not from Monday.
- **Day-of-year arithmetic in a self-join.** Comparing `EXTRACT(DOY …)` values works until New
  Year: 1 January is day 1, so the December days before it never fall within six. Subtracting
  the dates themselves (`d.spend_date - 6`) has no such seam.
- **`SUM(DISTINCT amount)`.** Distinct removes equal *amounts*, not duplicate rows. A capped
  campaign that spends 250.00 three days in a week has three different days of spend.

## In an interview

Ask whether the data has a row for every day. If it does, `ROWS` and `RANGE` agree and either is
fine; if it doesn't, say that you'll use a `RANGE` frame with an interval (or build a calendar
first), and check the edges out loud: does "seven days" include today, and is a spend exactly a
week ago in or out?
