---
id: 42
slug: parcel-weight-by-depot
title: Parcels and weight per depot
difficulty: medium
categories: [json, joins, aggregation]
domain: logistics
ordered: false
hints:
  - "`jsonb_array_elements(s.parcels)` turns one shipment's array into one row per parcel. Put it in a `LATERAL` join so it can read each shipment's column, and start from `depots` so every depot gets a row."
  - A `CROSS JOIN LATERAL` drops a shipment whose array is empty, because the function returns no rows for it. After unnesting there is one row per parcel, so a plain count of rows is no longer a count of shipments.
  - "LEFT JOIN LATERAL jsonb_array_elements(s.parcels) AS p(parcel) ON true, then COUNT(DISTINCT s.shipment_id) for shipments and COUNT(p.parcel) for parcels."
added: 2026-12-06
---

Tarnway Logistics' depot managers want a load summary: how many shipments each depot sent out,
how many parcels that was, and how heavy they were.

A shipment can be several parcels. When it's booked, its parcels are listed in the `parcels`
column of `shipments`, a `jsonb` array with one small object per parcel:

```json
[{"weight_kg": 2.5, "fragile": true}, {"weight_kg": 9.5, "fragile": false}]
```

- `weight_kg` is the parcel's weight in kilograms, a JSON number with at most two decimals. A
  parcel that hasn't been weighed yet has no `weight_kg` key, or `"weight_kg": null`. It still
  counts as a parcel, but adds nothing to the weight.
- `fragile` is a JSON boolean. A parcel is fragile only when it is `true`; `false` and a missing
  key both mean not fragile.
- The array can be empty (`[]`) when the booking is made before the parcels are scanned. That
  shipment still counts as a shipment, with 0 parcels.

Every shipment belongs to the depot in `origin_depot_id`.

**Output columns**, in this order:

| Column | Meaning |
|---|---|
| `depot_id` | the depot |
| `depot_name` | the depot's `name` |
| `shipments` | number of shipments from the depot |
| `parcels` | number of parcels in those shipments |
| `total_weight_kg` | sum of the weighed parcels' `weight_kg`, a number (no rounding needed); `0` if there are none |
| `heaviest_parcel_kg` | the largest `weight_kg` of any of its parcels, a number; NULL if none of its parcels is weighed |
| `fragile_parcels` | number of parcels with `"fragile": true` |

Return **one row per depot in `depots`**, including depots with no shipments (counts and total
`0`, heaviest parcel NULL). Row order doesn't matter.
