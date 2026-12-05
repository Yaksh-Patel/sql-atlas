---
id: 27
slug: depot-on-time-vs-network
title: Depot on-time rate against the network
difficulty: medium
categories: [ctes, aggregation, joins]
domain: logistics
ordered: false
hints:
  - Two levels of aggregation in one result. Count delivered and on-time shipments per depot in one CTE, then get the network figures from those counts.
  - The network rate is all on-time shipments over all delivered shipments, not the average of the depot rates. And COUNT returns bigint, so watch the division.
  - Keep the unrounded rates and round only at the end, including the gap ROUND(depot_rate - network_rate, 1).
added: 2026-12-06
---

Tarnway Logistics reviews punctuality every month. For **March 2024**, the operations director
wants each depot's on-time rate next to the rate for the whole network, and how far above or
below the network each depot sits.

A shipment belongs to the depot in its `origin_depot_id`, and to March 2024 if its
`promised_date` falls in March 2024 (1 to 31 March), whenever it was delivered. A shipment is
**on time** if it was delivered on or before its promised date, at any time of day: a hand-over at
23:30 on the promised date is on time, and one at 00:00 the next day is late.

Only **delivered** shipments count. Shipments still in transit have no `delivered_at` (it is
NULL) and are left out of every figure, for a depot and for the network.

- A depot's **on-time rate** is its on-time shipments as a percentage of its delivered
  shipments.
- The **network rate** is the same percentage over every depot's delivered shipments taken
  together, so a depot with many deliveries weighs more than a depot with few.
- The **gap** is the depot's rate minus the network rate, in percentage points. It is negative
  for a depot below the network.

Round each percentage and the gap with `ROUND(…, 1)`, using the exact (unrounded) rates for the
gap: compute the difference first, then round it. A depot with no delivered shipments for March
2024 has no rate and is left out, as are depots with no shipments at all. If no shipment for
March 2024 has been delivered, the result is empty.

**Output columns**, in this order:

| Column | Meaning |
|---|---|
| `depot_id` | the depot |
| `depot_name` | the depot's `name` |
| `delivered` | the depot's delivered shipments promised for March 2024 |
| `on_time_pct` | the depot's on-time rate, as a percentage rounded to 1 decimal place |
| `network_on_time_pct` | the network rate, rounded to 1 decimal place (the same on every row) |
| `diff_pp` | the depot's rate minus the network rate, in percentage points, rounded to 1 decimal place |

Return one row per depot with at least one delivered shipment promised for March 2024. Row order
doesn't matter.
