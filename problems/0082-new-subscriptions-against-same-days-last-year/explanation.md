## Approach

Year-over-year on a **partial** year is about building two windows of matching length, and the
whole problem is getting their ends right. Do it once, in a CTE, and the counting is simple.

1. **The cut-off comes from the data.** `MAX(started_at)::date` is the last day the snapshot
   covers. Taking the date, not the timestamp, matters: the latest sign-up might be at 06:30, but
   the report is about whole days.
2. **Make each window half-open.** Instead of "up to and including the last day", say "before
   midnight that ends it": `started_at >= from AND started_at < to`, where `to` is the day after
   the last day. A `date` compared with a `timestamp` means midnight, so `cut_day + 1` covers every
   time on the cut-off day, `23:59:59` included, without fiddling with times.
3. **Last year's last day is the cut-off minus a year.** Postgres clamps a 29 February to the end
   of the month, which is exactly the rule in the statement:

```sql
(cut_day - interval '1 year')::date + 1 AS last_to  -- 29 Feb minus a year is 28 Feb
```

   Subtract the year from the **date** first, then add the day. The other order,
   `(cut_day + 1) - interval '1 year'`, gives the same answer most of the time, but for a cut-off
   of 28 February 2025 it lands on 1 March 2024 and lets the leap day 29 February 2024 in.
4. **Start from `plans`.** A tier with no sign-ups in one window (or both) still needs a row, so
   `FROM plans p LEFT JOIN subscriptions s`, and count each window with a filtered count of a
   column from `s`, which is `0` for a tier with no match:

```sql
COUNT(s.subscription_id) FILTER (WHERE s.started_at >= w.this_from AND s.started_at < w.this_to)
```

5. **Growth** divides by last year's count, so guard it: `NULLIF(last_year_subs, 0)` turns the
   division into `NULL` instead of an error, and `100.0` keeps it out of integer arithmetic.

Comparing `(EXTRACT(MONTH …), EXTRACT(DAY …))` pairs within the two years works too, and handles
the leap day the same way: `(2, 29) <= (2, 29)` keeps all of a 28-day February, while
`(2, 29) > (2, 28)` leaves out a leap day after a 28 February cut-off. So does casting to a date
and using `BETWEEN` on dates (both ends are then whole days).

## Common mistakes

- **The whole of last year.** `EXTRACT(YEAR FROM started_at) = year - 1` gives last year twelve
  months against this year's seven or eight, and every tier seems to shrink. The point of "year to
  date" is like for like.
- **The latest timestamp minus a year.** With `cut_at = MAX(started_at)`, this year is fine (no
  row is later than the maximum), but `started_at <= cut_at - interval '1 year'` stops last year's
  window at that time of day. A sign-up at 21:00 on last year's matching day is lost because this
  year's latest happened to be at 14:07.
- **`BETWEEN` a timestamp and a date.** `started_at BETWEEN '2025-01-01' AND cut_day` compares with
  midnight at the **start** of the cut-off day, so almost all of the cut-off day, the one you know
  has data, drops out, and the same on last year's side.
- **An inner join of two per-window counts.** Counting each year in its own CTE is fine; joining
  them with `JOIN` drops a tier that had nothing in either window, and a tier missing from both
  disappears entirely. `LEFT JOIN` both onto `plans` and `COALESCE` the counts to `0`.
- **Integer division.** Counts are integers, so `100 * (this - last) / last` is truncated before
  `ROUND` sees it: 3 to 4 gives `33`, not `33.3`.
- **Day of the year.** `EXTRACT(DOY …)` looks like "the same days", but day 60 is 29 February in a
  leap year and 1 March otherwise. With a 29 February cut-off it lets 1 March of last year in; with
  a 1 March cut-off after a leap year it leaves 1 March out. Subtracting 365 days fails the same way.

## In an interview

Ask two questions before writing anything: what "today" is (in a snapshot, the latest date in the
data, never `CURRENT_DATE`, which makes the answer change every day), and whether the cut-off day
counts. Then say what you'll do with 29 February. Interviewers bring it up because there are two
defensible answers (28 February, or 1 March to keep the window the same number of days); naming
one and making it a single line in the window CTE is what they want to see.
