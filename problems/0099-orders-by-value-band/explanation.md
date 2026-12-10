## Approach

Two separate jobs: put each order in a band, and make sure every band shows up.

For the first, round the amount **down** to a multiple of 25. `floor` does the rounding, so
24.99 gives 0, 25.00 gives 25 and 49.99 gives 25: a value on an edge goes up into the band it
starts. Everything from 200 up shares one open band, so cap the start at 200:

```sql
LEAST(floor(amount / 25) * 25, 200) AS band_from
```

For the second, a `GROUP BY` over `orders` can only make groups for bands that have rows. An
empty band has no order to carry it into the result, so build the list of bands yourself and
join the orders onto it:

```sql
FROM generate_series(0, 200, 25) AS b (band_from)
LEFT JOIN order_bands o ON o.band_from = b.band_from
```

An empty band keeps one row, with NULL in every order column. `COUNT(o.order_id)` skips that
NULL and gives 0. Group and sort by the numeric `band_from`, and build the text label from it in
the `SELECT` with a `CASE` for the `'200+'` band.

Other correct forms: `width_bucket(amount, 0, 200, 8)` numbers the bands 1 to 9 for you (it also
puts an edge value in the bucket above, and anything from 200 up in bucket 9), or a list of
band edges with a scalar `COUNT(*)` subquery per band, which needs no join at all.

## Common mistakes

- **`BETWEEN` for the band.** `amount BETWEEN 25 AND 50` includes both ends, so an order of
  exactly 50.00 is counted in 25–50 and again in 50–75. Use `>=` for the lower edge and `<` for
  the upper one.
- **`amount::int` instead of `floor`.** Casting `numeric` to `int` rounds to the nearest whole
  number; it doesn't cut the pence off. 24.50 becomes 25 and moves up a band.
- **No list of bands.** Grouping the orders by their band gives the right counts for the bands
  that have orders, and simply leaves the empty ones out.
- **`COUNT(*)` after the `LEFT JOIN`.** The NULL row of an empty band is still a row, so it
  shows 1, not 0.
- **Forgetting to cap the top band.** Without `LEAST(…, 200)`, an order of 230.00 starts a band
  at 225. That band isn't in the list, so the order matches nothing and quietly drops out.
- **Sorting by the label.** The labels are text: `'100-125'` sorts before `'25-50'`. Sort by the
  number the band starts at.

## In an interview

Say which side of each edge a value belongs to before you write anything; "25 to 50" is
ambiguous until you do. And mention that an empty band matters in a report like this: a chart
that skips the empty 175–200 bar makes the distribution look smoother than it is.
