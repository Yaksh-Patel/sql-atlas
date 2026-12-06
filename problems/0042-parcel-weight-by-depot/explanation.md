## Approach

Unnest each shipment's array into one row per parcel with `jsonb_array_elements`, and aggregate
per depot. Two joins decide who survives: `depots LEFT JOIN shipments` keeps a depot with no
shipments, and a **left** lateral join keeps a shipment whose array is empty, as a single row with
a NULL parcel:

```sql
LEFT JOIN LATERAL jsonb_array_elements(s.parcels) AS p(parcel) ON true
```

After the unnest, a row is a parcel, not a shipment. So shipments are `COUNT(DISTINCT
s.shipment_id)` and parcels are `COUNT(p.parcel)`, which skips the NULL row an empty shipment
leaves. The weights come out with `->>` and a cast to `numeric`; a missing key or JSON `null`
gives NULL, which `SUM` and `MAX` ignore. `COALESCE(SUM(…), 0)` covers a depot with no weighed
parcel, and `(p.parcel->>'fragile')::boolean` is true only for `true`.

The alternatives count per shipment first (`jsonb_array_length` plus subqueries), or use
`jsonb_to_recordset` to get typed columns and count shipments in a separate CTE.

## Common mistakes

- **`CROSS JOIN LATERAL`.** For `[]` the function returns no rows, so the shipment vanishes from
  the count. A depot with no shipments vanishes too: its `s.parcels` is NULL, which also gives no
  rows.
- **Counting rows as shipments.** `COUNT(s.shipment_id)` after the unnest counts a shipment once
  per parcel.
- **`COUNT(*)` for parcels.** With the left lateral join, an empty shipment, and a depot with no
  shipments, is still one row, so it counts as one parcel.
- **`MAX` on the text.** `MAX(p.parcel->>'weight_kg')` compares strings: `'9.5'` beats `'12.0'`
  because `9` comes after `1`.
- **Counting the fragile key.** `COUNT(p.parcel->>'fragile')` counts every parcel that has the
  flag, including `"fragile": false`.
- **No `COALESCE` on the total.** A depot whose parcels are all unweighed, or that has none, gets
  NULL instead of 0.
- **An inner join to shipments.** Depots with nothing sent disappear instead of showing zeros.

## In an interview

Point out the grain change: unnesting a JSON array is a one-to-many join, with the same fan-out
risk as joining to an order-lines table. Say which counts you take before the unnest (shipments)
and which after (parcels), or aggregate per shipment first.
