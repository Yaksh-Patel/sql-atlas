---
id: 68
slug: parcels-that-fit-on-the-first-van
title: Parcels that fit on the first van
difficulty: easy
categories: [running-totals, window-functions]
domain: logistics
ordered: true
hints:
  - Walk each depot's queue in loading order and keep a running total of the weight so far. A window function can do that without collapsing the rows.
  - Weights are all positive, so the running total only goes up. Once it passes 150 kg it stays above, which is exactly "stop at the first parcel that doesn't fit". Watch out for parcels queued at the same moment, though.
  - "SUM(weight_kg) OVER (PARTITION BY depot_id ORDER BY queued_at, parcel_id), then keep the rows where that total is <= 150. Leave out parcel_id and the default frame adds tied parcels together in one step."
added: 2026-12-10
---

Every morning at Tarnway Logistics, the first van out of each depot is a small electric city van
with a load limit of **150 kg**. The parcels for the first loop wait in a queue at the loading
bay, and the van is loaded from the front of the queue.

`loading_queue` has one row per parcel waiting at a depot this morning: the depot, the moment the
parcel joined the queue (`queued_at`), and its weight in kilograms (always more than 0, at most
two decimals).

Load each depot's van like this:

- Take parcels in **queue order**: earliest `queued_at` first. Parcels that joined the queue at
  the same moment go in `parcel_id` order, lowest first.
- Keep loading while the van stays **at or under 150 kg**. A parcel that brings the load to
  exactly 150.00 kg goes on.
- **Stop at the first parcel that would take the load over 150 kg.** That parcel and every parcel
  behind it wait for the next van, even a lighter one that would still fit. Nobody jumps the queue.

Each depot has its own van, which starts empty.

**Output columns**, in this order:

| Column | Meaning |
|---|---|
| `depot_id` | the depot |
| `parcel_id` | a parcel that goes on that depot's first van |
| `weight_kg` | its weight, as in the table |
| `loaded_kg` | the total weight on the van once this parcel is loaded (a number) |

Return one row per parcel that goes on a first van. Order the rows by `depot_id`, then in loading
order (`ORDER BY depot_id, queued_at, parcel_id`).
