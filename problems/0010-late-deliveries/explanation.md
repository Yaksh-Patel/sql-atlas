## Approach

The promise is a calendar day, so turn the delivery moment into a calendar day too and compare
dates with dates. Subtracting two dates in Postgres gives an integer number of days, which is
exactly the `days_late` column:

```sql
delivered_at::date - promised_date AS days_late
...
WHERE delivered_at::date > promised_date
```

The NULLs take care of themselves: for a shipment in transit `delivered_at::date > promised_date`
is NULL, not true, so `WHERE` drops it. Comparing the timestamp with the next midnight,
`delivered_at >= promised_date + 1`, is an equivalent filter.

## Common mistakes

- **Comparing the timestamp with the date directly.** `delivered_at > promised_date` turns the
  date into midnight at the *start* of the promised day, so a delivery at 09:45 on that day counts
  as late.
- **`>` against the next midnight.** `delivered_at > promised_date + INTERVAL '1 day'` lets a
  delivery at exactly 00:00 the next day through as on time. Use `>=`.
- **Subtracting day-of-month numbers.** `EXTRACT(DAY FROM delivered_at) - EXTRACT(DAY FROM
  promised_date)` gives 2 − 30 = −28 for a parcel promised on 30 January and delivered on
  2 February.
- **Rounding elapsed hours.** Dividing the elapsed seconds by 86,400 and rounding turns a delivery
  at 18:30 the next day (1.77 days after the promised date's midnight) into 2 days late.
- **Counting parcels still in transit as late.** The statement leaves them out. `WHERE
  delivered_at IS NULL OR …` adds them with a NULL `days_late`.

## In an interview

Ask what "late" means before writing anything: after the promised *day*, or after a promised
*time*? Then say how you compare a date with a timestamp, and which way round the cast goes:
casting the timestamp down to a date keeps the whole promised day, while letting the date become
a timestamp puts the deadline at midnight at its start.
