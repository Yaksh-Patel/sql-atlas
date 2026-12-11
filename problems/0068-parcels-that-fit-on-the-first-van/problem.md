---
id: 68
slug: parcels-that-fit-on-the-first-van
title: Parcels that fit on the first van
difficulty: easy
categories: [running-totals, window-functions]
domain: logistics
ordered: true
hints:
  - "Walk each depot's queue in loading order and keep a running total of the weight so far. A window function can do that without collapsing the rows."
  - "Weights are all positive, so the running total only goes up. Once it passes 150 kg it stays above, which is exactly 'stop at the first parcel that doesn't fit'. Parcels queued at the same moment must still be added one at a time."
  - "SUM(weight_kg) OVER (PARTITION BY depot_id ORDER BY queued_at, parcel_id), then keep the rows where that total is <= 150. Leave out parcel_id and the default frame adds tied parcels together in one step."
added: 2026-12-10
---

Every morning the first van out of each Tarnway Logistics depot is a small electric van with a
load limit of 150 kg, loaded from the front of the parcel queue at the loading bay.

Load each depot's van, starting empty, like this:

- Take parcels in queue order: earliest `queued_at` first, and lowest `parcel_id` first among
  parcels queued at the same moment.
- Keep loading while the van stays at or under 150 kg (exactly 150.00 kg is fine).
- Stop at the first parcel that would take it over 150 kg. That parcel and every one behind it
  wait for the next van, even a lighter one that would still fit.

For example, a queue of 60, 50, 45 and 10 kg loads the first two (60 then 110 kg on board). The
45 kg parcel would make 155 kg, so it and the 10 kg parcel behind it wait.

| Column | Meaning |
|---|---|
| `depot_id` | the depot |
| `parcel_id` | a parcel that goes on that depot's first van |
| `weight_kg` | its weight, as in the table |
| `loaded_kg` | the total weight on the van once this parcel is loaded |

One row per parcel that goes on a first van. Order by `depot_id`, lowest first, then in loading
order.
