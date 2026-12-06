## Approach

Counting working days is easiest one day at a time. `generate_series` turns each absence into
its days, from `starts_on` to `ends_on` inclusive, and a correlated count keeps only the days
that are a weekday and not a holiday:

```sql
WHERE EXTRACT(ISODOW FROM g.day) < 6
  AND NOT EXISTS (SELECT 1 FROM public_holidays h WHERE h.holiday_on = g.day::date)
```

Each part of that condition handles one of the awkward cases on its own:

- `ISODOW` numbers Monday 1 to Sunday 7, so `< 6` is Monday to Friday.
- `NOT EXISTS` asks whether the date is in the table at all, so a date listed for both regions
  is still one day off.
- The weekday test and the holiday test are joined by `AND`, so a holiday on a Saturday is
  already out for being a Saturday and can't take a second day off.

Putting the count in a scalar subquery in the `SELECT` list gives every absence exactly one row,
including the ones with nothing to count: `COUNT(*)` over no rows is `0`, not a missing row.

`generate_series` over two dates and an interval returns timestamps (`timestamp with time
zone`), not dates; that is why the holiday test casts with `g.day::date`. Comparing a timestamp
with a date also works here (the date is treated as midnight), but the cast keeps the types
honest, and it matters as soon as you want to show the days themselves.

The other route is to count weekdays and then subtract the holidays. It works, but only if you
subtract the **distinct** holiday dates that fall **on a weekday**, which is exactly where the
two most common mistakes below come from.

## Common mistakes

- **Treating `ends_on` as exclusive.** Stopping the series at `ends_on - 1` (or using
  `ends_on - starts_on` as the length) loses the last day: a one-day absence comes out as 0.
- **Counting calendar days.** `ends_on - starts_on + 1` minus the holidays never takes off
  Saturdays and Sundays, so a fortnight's leave counts 14 instead of 10.
- **Mixing up `DOW` and `ISODOW`.** `EXTRACT(DOW …)` numbers Sunday 0 and Saturday 6;
  `EXTRACT(ISODOW …)` numbers Monday 1 and Sunday 7. `EXTRACT(DOW …) NOT IN (6, 7)` keeps every
  Sunday as a working day.
- **Subtracting weekend holidays.** Christmas Day on a Sunday is listed on its real date and a
  substitute Tuesday is listed as well. Weekdays minus every holiday in the range takes off the
  Sunday a second time, and a single Sunday absence can even come out as `-1`.
- **Subtracting `COUNT(*)` of holidays.** Christmas Day is on both regions' lists, so it has two
  rows; counting rows instead of distinct dates takes the day off twice.
- **Filtering in `WHERE`, then grouping.** Joining absences to their days, dropping the weekend
  and holiday days in `WHERE` and grouping leaves no rows at all for an absence over a weekend
  or an Easter break, so it disappears instead of showing 0. Count in a subquery, or `LEFT JOIN`
  the counts back to `absences` with `COALESCE(…, 0)`.

## In an interview

Pin down the definitions before writing SQL: are both ends included, what is a weekend, and can
a holiday appear twice or land on a weekend? Each answer changes the count. It is also worth
saying that a real system would keep a calendar table with one row per date and an
`is_working_day` flag, so this becomes a simple join and count.
