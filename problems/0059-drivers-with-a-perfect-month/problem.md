---
id: 59
slug: drivers-with-a-perfect-month
title: Drivers with a perfect month
difficulty: medium
categories: [having, aggregation, dates]
domain: logistics
ordered: true
hints:
  - "Group each driver's June shipments together. Both conditions, enough shipments and none late, are about the whole group, so test them after grouping. If you drop the late rows before grouping, there is nothing late left to find."
  - "Count the late shipments in each group and require that count to be 0. A shipment still out has no `delivered_at`, so a comparison with it is unknown, not true; make sure it counts as late."
  - "HAVING COUNT(*) >= 5 AND COUNT(*) FILTER (WHERE s.delivered_at IS NULL OR s.delivered_at::date > s.promised_date) = 0"
added: 2026-12-09
---

Tarnway Logistics gives a "perfect month" bonus to drivers who kept every delivery promise. The
bonus for June 2025 is being worked out now, after the month has closed.

A shipment belongs to June 2025 if its `promised_date` is from 1 to 30 June 2025, whenever it was
delivered and even if it hasn't been delivered yet. Shipments promised for other months don't
count, for or against a driver.

A June shipment is **on time** if it was handed over on or before its promised date, at any time
of day. A shipment still out (no `delivered_at`) has missed its promise and **counts as late**.
A driver has a **perfect month** with at least 5 June shipments and none of them late.

For example, a driver with five June shipments, all handed over on their promised dates, the
last at 23:59 on 30 June, has a perfect month with 5 deliveries. Had that last one been handed
over at 00:00 on 1 July, or were it still out, they would not.

| Column | Meaning |
|---|---|
| `driver_id` | the driver |
| `full_name` | the driver's name, from `drivers` |
| `deliveries` | how many of their shipments were promised for June 2025 |

One row per driver with a perfect month; if nobody has one, no rows. Order by `deliveries`,
highest first, then by `driver_id`, lowest first.
