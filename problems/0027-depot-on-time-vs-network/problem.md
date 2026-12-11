---
id: 27
slug: depot-on-time-vs-network
title: Depot on-time rate against the network
difficulty: medium
categories: [ctes, aggregation, joins]
domain: logistics
ordered: false
hints:
  - "Two levels of aggregation in one result: count delivered and on-time shipments per depot first, then get the network figures from those counts (total on-time over total delivered), not by averaging the depot rates."
  - Counts are whole numbers, and dividing two whole numbers drops the fraction, so make the division decimal. Keep the rates unrounded until the very end, including when you subtract them for the gap.
  - "COUNT(*) FILTER (WHERE delivered_at::date <= promised_date) for on time, then ROUND(100.0 * on_time / delivered - network_pct, 1) for the gap."
added: 2026-12-06
---

Tarnway Logistics reviews punctuality every month. For **March 2024**, the operations director
wants each depot's on-time rate next to the whole network's, and the gap between them.

A shipment belongs to the depot in `origin_depot_id`, and to March 2024 if its `promised_date`
is from 1 to 31 March 2024, whenever it was delivered. It is **on time** if delivered on or
before its promised date, at any time of day: 23:30 on the promised date is on time, 00:00 the
next day is late. Only **delivered** shipments count; those still in transit (`delivered_at` is
NULL) are left out of every figure.

A depot's **on-time rate** is its on-time shipments as a percentage of its delivered shipments.
The **network rate** is the same percentage over all depots' delivered shipments taken together,
so a busier depot weighs more. The **gap** is the depot's exact rate minus the exact network
rate, in percentage points, rounded only after subtracting. For example, depots with 1 of 7 and
5 of 7 on time have rates of 14.3 and 71.4 and a network rate of 42.9 (6 of 14); the second
depot's gap is 28.6, from 71.43 minus 42.86.

| Column | Meaning |
|---|---|
| `depot_id` | the depot |
| `depot_name` | its `name` |
| `delivered` | its delivered shipments promised for March 2024 |
| `on_time_pct` | its on-time rate, rounded to 1 decimal place |
| `network_on_time_pct` | the network rate, rounded to 1 decimal place (the same on every row) |
| `diff_pp` | the gap, rounded to 1 decimal place; negative below the network |

One row per depot with at least one delivered shipment promised for March 2024; if there are
none, no rows. Row order doesn't matter.
