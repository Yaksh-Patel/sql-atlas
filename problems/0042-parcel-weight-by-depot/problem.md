---
id: 42
slug: parcel-weight-by-depot
title: Parcels and weight per depot
difficulty: medium
categories: [json, joins, aggregation]
domain: logistics
ordered: false
hints:
  - Unnest each shipment's array into one row per parcel with the jsonb array-elements function, in a lateral join so it can read each shipment's column. Start from `depots` so every depot gets a row.
  - A plain (inner) lateral join drops a shipment whose array is empty, because the function returns no rows for it, so make it an outer one. After unnesting there is one row per parcel, so counting rows no longer counts shipments.
  - "`LEFT JOIN LATERAL jsonb_array_elements(s.parcels) AS p(parcel) ON true`, then `COUNT(DISTINCT s.shipment_id)` for shipments and `COUNT(p.parcel)` for parcels."
added: 2026-12-06
---

Tarnway Logistics' depot managers want a load summary: how many shipments each depot sent out,
how many parcels that was, and how heavy they were.

A shipment leaves from the depot in `origin_depot_id`. Its parcels are listed in `parcels`, a
`jsonb` array with one object per parcel, such as
`[{"weight_kg": 2.5, "fragile": true}, {"weight_kg": 9.5, "fragile": false}]`.

- `weight_kg` is a JSON number. A parcel that hasn't been weighed has no `weight_kg` key, or a
  JSON `null`: it is still a parcel, but adds no weight.
- A parcel is fragile only when `fragile` is `true`; `false` or no key means not fragile.
- The array can be empty (`[]`) when a shipment was booked before its parcels were scanned. It
  is still a shipment, with 0 parcels.

For example, a depot whose three shipments hold a 2.5 kg fragile parcel and a 9.5 kg one, a
single 12.0 kg parcel, and no parcels at all has 3 shipments, 3 parcels, 24.0 kg in total, a
heaviest parcel of 12.0 and 1 fragile parcel.

Summarise every depot's load.

| Column | Meaning |
|---|---|
| `depot_id` | the depot |
| `depot_name` | its `name` |
| `shipments` | the number of shipments from it |
| `parcels` | the number of parcels in those shipments |
| `total_weight_kg` | the total weight of its weighed parcels, unrounded; 0 if none is weighed |
| `heaviest_parcel_kg` | the weight of its heaviest parcel; blank (NULL) if none is weighed |
| `fragile_parcels` | the number of fragile parcels |

One row per depot in `depots`, including depots with no shipments (zero counts and weight, and a
blank heaviest parcel). Row order doesn't matter.
