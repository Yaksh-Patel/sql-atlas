## Approach

The answer has a row for every ward at every shift change, so build that grid first and only
then look at the stays. The shift changes are a regular series: 07:00 on the first day, then
every 8 hours, up to 23:00 on the last day. Adding a `time` to a `date` gives a plain
`timestamp`, so the series is made of timestamps too:

```sql
generate_series(p.first_day + time '07:00', p.last_day + time '23:00', interval '8 hours')
```

`CROSS JOIN` the series with `wards` to get every pair. Then `LEFT JOIN` the stays on the
ward and the half-open interval test, so a pair with nobody on the ward survives as one row
with NULL stay columns:

```sql
AND s.admitted_at <= c.shift_at
AND (s.discharged_at > c.shift_at OR s.discharged_at IS NULL)
```

Finally `GROUP BY` ward and shift change and `COUNT(s.stay_id)`, which skips that NULL row and
gives 0 for an empty ward.

Half-open intervals (start included, end excluded) are what make moves between wards come out
right: the old stay ends at 15:00 and the new one starts at 15:00, so at 15:00 exactly one of
them covers the moment.

The alternatives build the shift changes from a series of days plus the three handover times
and count with a correlated subquery, or count stays admitted by `t` minus stays already
discharged by `t`: a NULL `discharged_at <= t` is never true, so a patient still on the ward is
never subtracted.

## Common mistakes

- **An inner join to stays.** A ward with nobody on it at a handover has no matching stay, so
  the row disappears instead of showing 0.
- **`BETWEEN`.** It includes both ends, so a patient discharged at exactly 15:00 still counts at
  15:00, and a patient moved at 15:00 counts on both wards.
- **Forgetting the NULL discharge.** `s.discharged_at > c.shift_at` is NULL for a patient still
  on the ward, and a join condition that is NULL fails, so the fullest wards look emptiest.
- **`COUNT(*)` after the `LEFT JOIN`.** The kept row for an empty ward is still a row, so it
  counts as 1.
- **Ending the series at `last_day`.** As a timestamp, `last_day` is midnight at the start of
  that day, so its three handovers never appear. End at `last_day + time '23:00'`.
- **`generate_series` on two dates.** Postgres picks the `timestamp with time zone` version, so
  `shift_at` prints as `2025-03-03 07:00:00+00`. Start from `first_day + time '07:00'`, or cast
  the days back with `::date` before adding the times.

## In an interview

State the interval convention before writing any SQL: "on the ward at `t` means admitted at or
before `t` and not yet discharged at `t`". Half-open intervals are the usual choice because
consecutive stays then never overlap and never leave a gap. Also say how a still-open stay is
stored (NULL here; some systems use a far-future date) and that you are building a calendar
first, so empty slots show as zeros instead of vanishing.
