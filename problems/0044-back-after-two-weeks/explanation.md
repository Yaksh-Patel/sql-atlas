## Approach

Every return compares a play day with the one before it for the same player, which is what
`LAG` is for. Two things have to be right before it runs: the rows, and the order.

1. **One row per player per play day.** `SELECT DISTINCT player_id, started_at::date` collapses a
   busy day to one row, so the day before a return is always a different date.
2. **The previous day per player, in time order.**

```sql
LAG(play_day) OVER (PARTITION BY player_id ORDER BY play_day) AS last_played_on
```

3. Subtracting two `date`s gives a whole number of days, which is exactly the gap the statement
   asks for: `play_day - last_played_on >= 14`. On a first play day `LAG` is NULL, the
   subtraction is NULL, and the `WHERE` drops the row without any extra code.
4. Only now keep the 2024 return days. The filter has to come after `LAG`, because the previous
   day may be in 2023.

You can also skip step 1 and run `LAG` over the sessions ordered by `started_at`: a second
session on the same day then has a gap of 0, so it never counts.

## Common mistakes

- **Timestamps instead of dates.** `started_at - LAG(started_at) >= INTERVAL '14 days'` misses a
  player who played at 23:50 and came back just after midnight 14 dates later (13 days and a
  few minutes), and the days in that interval can be one short of the date difference.
- **`> 14`.** "14 or more days" includes 14.
- **No `PARTITION BY player_id`.** The previous row is whoever played last, usually someone else,
  so breaks disappear behind other players' sessions.
- **The first play day as a return.** With no previous day there is nothing to return from;
  adding `OR last_played_on IS NULL` turns every new player into a comeback.
- **Ordering by `session_id`.** Ids are not in time order, so the "previous" session can be a
  later one and the gaps come out wrong or negative.
- **Filtering to 2024 before `LAG`.** The December 2023 sessions are gone by the time `LAG` looks
  for them, so a January comeback looks like a first day.
- **One row per session.** Looking up the previous play day for each session, not each day,
  reports a return day with three sessions three times.

## In an interview

Ask how the gap is measured before you write it: calendar days and elapsed hours give different
answers around midnight, and "14 days away" usually means the date difference. Mention that
filters on the reporting window go after the window function, not before, whenever the function
needs to see rows outside the window.
