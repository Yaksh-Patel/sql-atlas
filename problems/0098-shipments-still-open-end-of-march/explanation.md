## Approach

Both conditions go in one `WHERE`, and each has a well-known way to go wrong.

**The month.** `picked_up_at` is a timestamp, so give the month as a half-open range: from the
first moment of March, up to but not including the first moment of April.

```sql
WHERE picked_up_at >= TIMESTAMP '2025-03-01 00:00:00'
  AND picked_up_at <  TIMESTAMP '2025-04-01 00:00:00'
```

This takes every time of day on 31 March, and leaves out a pickup at exactly midnight on 1 April.
Casting to a date first (`picked_up_at::date BETWEEN '2025-03-01' AND '2025-03-31'`) is also
correct, because the cast drops the time.

**Open.** In SQL, a comparison with NULL is neither true nor false: `NULL <> 'delivered'` is
*unknown*, and `WHERE` keeps only rows where the whole condition is true. So a shipment with no
status yet has to be let in by name:

```sql
AND (status IS NULL OR status <> 'delivered')
```

`status IS DISTINCT FROM 'delivered'` says the same in one step: it treats NULL as an ordinary
value, different from `'delivered'`.

## Common mistakes

- **`status <> 'delivered'` on its own.** The shipments picked up most recently, which are the
  likeliest to have no scan yet, quietly vanish from the list. `status NOT IN ('delivered')` fails
  the same way.
- **`BETWEEN '2025-03-01' AND '2025-03-31'` on the timestamp.** The upper bound becomes
  `2025-03-31 00:00:00`, so everything picked up after midnight on the 31st is missed: the
  evening collections, on the busiest day of the month end.
- **`<= '2025-04-01'` as the end.** This one leaks the other way: a pickup at exactly
  00:00:00 on 1 April is counted as March. Use `<` with the first moment of the next month.
- **`EXTRACT(MONTH FROM picked_up_at) = 3`.** Without the year, a shipment stuck since March 2024
  joins the 2025 review.
- **Missing brackets around the `OR`.** `AND` binds tighter than `OR`, so
  `status <> 'delivered' OR status IS NULL AND <dates>` reads as
  `status <> 'delivered' OR (status IS NULL AND <dates>)`, and every open shipment with a status
  comes back, from any month.
- **Sorting by `shipment_id`.** Ids are booking numbers; the review goes in pickup order.

## In an interview

Say out loud that you're using a half-open range, `>=` the start and `<` the next start. It
works for dates, timestamps with fractions of a second and any bucket size, and it lets the
database use an index on `picked_up_at`, which casting the column to a date does not. Then ask
what a NULL status means in this data: here it means "not scanned yet", so it is open, but in
another table it might mean cancelled, and the filter would change.
