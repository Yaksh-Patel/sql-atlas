## Approach

A retention triangle is a cohort count turned sideways: one row per join month, one column per
month offset. Build it in layers.

1. **Cohorts.** One row per player with `date_trunc('month', joined_at)::date AS join_month`.
   This comes from `players`, not from `sessions`, so a player who never played is still in it.
2. **Activity.** Join each player's sessions, keep only `s.started_at >= c.joined_at` (linked
   guest sessions from before the account don't count), and label every session with its month
   offset. Count calendar months from the year and the month together, so the day never matters
   and December to January is 1:

```sql
(EXTRACT(YEAR FROM s.started_at) * 12 + EXTRACT(MONTH FROM s.started_at))
  - (EXTRACT(YEAR FROM c.join_month) * 12 + EXTRACT(MONTH FROM c.join_month)) AS month_number
```

   `SELECT DISTINCT player_id, month_number` turns five sessions in a month into one row.
3. **Pivot.** `cohorts LEFT JOIN activity`, `GROUP BY join_month`, with `COUNT(DISTINCT
   c.player_id)` for the size (the join fans out to one row per active month) and one filtered
   count per column, `COUNT(DISTINCT a.player_id) FILTER (WHERE a.month_number = 1)`. A filtered
   `COUNT` is 0, never NULL, when nobody matches, so an empty month is already a zero.
4. **Observable or not.** The cut-off date is `MAX(started_at)::date`, over all sessions. Month k
   is over when the month after it starts no later than the day after the cut-off, so each column
   is a `CASE`:

```sql
CASE WHEN g.join_month + interval '2 months' <= o.last_day + 1
     THEN ROUND(100.0 * g.active_1 / g.cohort_size, 1) END AS month_1
```

   Comparing with `last_day + 1` (a date, so midnight at the end of the cut-off day) is what makes
   a cut-off on the 31st finish that month.

Other shapes work too. `age(date_trunc('month', started_at), join_month)` gives the month count
through its year and month fields. You can build the grid first, every cohort crossed with
`generate_series(0, 3)`, left-join the active players per cell and pivot the long rows with
`MAX(pct) FILTER (WHERE month_number = 1)`. Or give each player a 0/1 flag per month and take
`ROUND(100 * AVG(flag), 1)` per cohort.

## Common mistakes

- **Months from the month number alone.** `EXTRACT(MONTH FROM started_at) - EXTRACT(MONTH FROM
  join_month)` is fine until a cohort crosses New Year: January is month −11 for a December
  cohort, so its month 1 comes out 0.0. The year has to be in the count.
- **0.0 turned into NULL.** Computing one share per cohort and month from the activity rows,
  then pivoting with `MAX(CASE WHEN month_number = 2 THEN pct END)`, leaves no row (so NULL) for
  a month in which nobody played. NULL here means "not seen yet"; an observed month with nobody
  in it is a real 0.0.
- **A month counted as soon as it starts.** Comparing with `date_trunc('month', cut-off)` treats
  the month of the cut-off as observable. With data up to 14 June, June's figure covers two weeks
  and looks like a collapse in retention; the statement says it is NULL.
- **The cut-off day left out.** `join_month + interval '4 months' <= MAX(started_at)` needs a
  session in the following month before it calls a month over, so a cut-off at 23:10 on 30
  September leaves September NULL. The statement counts the whole cut-off day as seen.
- **Counting sessions.** `COUNT(*)` (or `COUNT(player_id)` without `DISTINCT`) over session rows
  counts a player once per session, and shares go over 100.
- **Linked guest sessions.** Without `started_at >= joined_at`, a guest session on the morning a
  player signed up makes them active in month 0. Their offset is 0 (same month), so filtering
  `month_number >= 0` doesn't catch it.
- **An inner join to sessions.** Starting from the sessions, or joining them with `JOIN`, drops
  players who never played from the cohort size, inflating every share, and a cohort in which
  nobody played vanishes.
- **Today's date as the cut-off.** `CURRENT_DATE` is long after a snapshot ends, so every month
  looks observable and the unseen ones show 0.0. The end of the data comes from the data.

## In an interview

Pin down the three meanings of an empty cell before writing anything: "nobody came back" (0),
"we can't know yet" (NULL), and "this cohort doesn't exist" (no row). Then say how you define
the end of the data, and whether a partly seen month should be shown; most teams hide it,
because a half-month always looks like a drop. Mentioning that `age()` or `year * 12 + month`
both survive New Year shows you've been bitten by it before.
