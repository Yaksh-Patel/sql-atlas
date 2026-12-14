## Approach

Each currency needs two days picked out of its history, one for each column pair, and each pick
has its own sort. Number the days twice per currency, with the date as the second key both times:

```sql
ROW_NUMBER() OVER (PARTITION BY currency ORDER BY open_rate DESC, rate_date) AS high_rank,
ROW_NUMBER() OVER (PARTITION BY currency ORDER BY open_rate ASC,  rate_date) AS low_rank
```

`ROW_NUMBER` gives exactly one row number 1 per sort, and `rate_date` as the tie-break makes it
the earliest of the tied days. Note that the second sort is **not** the first one reversed:
the rate flips direction but the date stays earliest first. Reversing the whole first sort
(`open_rate ASC, rate_date DESC`) would hand a tied lowest to the latest day.

Then keep the rows numbered 1 in either list (one or two per currency: a single day can be both)
and fold them into one row per currency with conditional aggregates:

```sql
MAX(TO_CHAR(rate_date, 'Mon-YYYY')) FILTER (WHERE low_rank = 1) AS low_month
```

`MAX` here only lifts the one value out of its group; there is exactly one row with
`low_rank = 1`. `'Mon'` is the three-letter English month name and `'YYYY'` the year, so
`Sep-2024`.

Two other ways give the same rows. `DISTINCT ON (currency) … ORDER BY currency, open_rate DESC,
rate_date` picks the highest day in one query and `… ORDER BY currency, open_rate, rate_date` the
lowest in another; join the two on `currency`. Or put `FIRST_VALUE(rate_date)` over each of the
two sorts on every row and keep one row per currency with `DISTINCT`. Working month by month
also works, as long as the month keeps its year: take each month's highest and lowest opening
rate, then pick the month with the highest high (earliest month on a tie), which holds the
earliest day with that rate.

## Common mistakes

- **A month label without the year.** `'Mon'` alone, or grouping by the month number, puts May
  2023 and May 2024 together. The rate may be right, but the label can't say which May.
- **The wrong tie-break.** Without the date in the sort, which tied day comes first is up to the
  database. With `rate_date DESC` the latest wins. Sorting tied months by their label text
  (`Feb-2024` before `Oct-2023`) or by the month number ignores the year too.
- **The lowest as the highest sort reversed.** Taking the lowest as the last row of the highest
  sort, or with `LAST_VALUE` over it, reverses the date as well, so a tied lowest goes to the
  latest day.
- **Two rows per currency.** A `CASE` on each column without grouping leaves the high day and the
  low day as separate half-empty rows. The task asks for one row per currency.
- **One `CASE` deciding high or low.** `CASE WHEN high_rank = 1 THEN 'high' ELSE 'low' END` can
  give a row only one role, so a currency with a single day (or, working by month, one whose
  highest and lowest are in the same month) loses its low columns.
- **`MAX` of the label next to `MAX` of the rate.** `MAX(TO_CHAR(…))` is the alphabetically last
  label (`Sep-2023` beats `Jul-2024`), not the label of the day with the highest rate. Separate
  aggregates in one `SELECT` don't come from the same row.
- **Joining back on the extreme rate.** `MAX(open_rate)` then a join to the days with that rate
  gives two rows when the rate was reached twice.
- **Monthly averages.** Averaging each month first finds the month that was high on the whole,
  not the month that holds the highest day; a one-day spike in an otherwise ordinary month is
  lost.
- **The wrong format or column.** `'Month-YYYY'` pads the name to nine characters
  (`May      -2024`), and `'FMMonth'` writes `September`. `close_rate` is a different rate.

## In an interview

Say that there are two independent "pick one row per group" choices, each with its own sort and
its own tie-break, and spell out both tie-breaks: highest rate then earliest day, lowest rate then
earliest day. Then mention how the two picks come back together into one row (a conditional
aggregate or a join), and that the label needs the year whenever the history spans more than one.
