## Approach

This is a **gaps and islands** problem: find runs (islands) of consecutive dates.

1. Reduce events to one row per user per active date (`DISTINCT user_id, occurred_at::date`).
2. Number each user's dates in order with `ROW_NUMBER()`. Inside a run of consecutive dates the
   date and the row number both go up by one each step, so **date − row number** is constant
   for the whole run and changes whenever there is a gap. That constant names the island.
3. Group by user and island to get each streak's start and length.
4. Keep each user's longest streak, earliest first on ties, and sort.

The line that does the work is the anchor:

```sql
day - (ROW_NUMBER() OVER (PARTITION BY user_id ORDER BY day))::int AS anchor
```

For dates 3, 4, 5 and 8 March the row numbers are 1, 2, 3, 4, so the anchors are 2, 2, 2 and
4 March: one island of three days, then a new island.

Another common approach flags the start of each streak with
`LAG(day) … = day - 1`, then numbers streaks with a running `SUM` of the flags.

## Common mistakes

- **Skipping `DISTINCT`.** With two events on one date, the row number advances but the date
  doesn't, which splits the streak.
- **Counting all active days.** A streak needs *consecutive* dates.
- **Using the day of the year** (`EXTRACT(DOY …)`) as the counter. It resets on 1 January, so a
  streak over New Year breaks. Date arithmetic (`date - integer`) doesn't have that problem.
- **"Within 24 hours" instead of "consecutive dates".** Events at 09:00 on one day and 21:00 the
  next are 36 hours apart but on consecutive dates.
- **Breaking ties the wrong way** (latest streak instead of earliest), or **sorting by user**
  instead of by streak length.

## In an interview

Mention that "a day" needs a time zone: here it is the UTC date. In a real product you would
usually convert to the user's local time first (`occurred_at AT TIME ZONE …`), which can move
events across midnight and change streaks.
