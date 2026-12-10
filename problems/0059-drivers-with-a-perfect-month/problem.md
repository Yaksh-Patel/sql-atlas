---
id: 59
slug: drivers-with-a-perfect-month
title: Drivers with a perfect month
difficulty: medium
categories: [having, aggregation, dates]
domain: logistics
ordered: true
hints:
  - Group each driver's June shipments together. Both conditions, enough shipments and none late, are about the whole group, so they belong in HAVING. If you drop the late rows in WHERE first, there is nothing late left to find.
  - Count the late shipments in each group and require that count to be 0. A shipment still out has a NULL delivered_at, so a comparison with it is NULL, not true; make sure it counts as late.
  - "COUNT(*) FILTER (WHERE s.delivered_at IS NULL OR s.delivered_at::date > s.promised_date) = 0, next to COUNT(*) >= 5."
added: 2026-12-09
---

Tarnway Logistics gives a "perfect month" bonus to drivers who kept every delivery promise. The
bonus for **June 2025** is being worked out now, after the month has closed.

Each shipment in `shipments` is taken out for delivery by one driver, `driver_id`. A shipment
belongs to June 2025 if its `promised_date` falls in June 2025 (1 to 30 June), whenever it was
delivered, or if it hasn't been delivered yet. Shipments promised for other months don't count,
for or against a driver.

A June shipment is **on time** if it was delivered on or before its promised date, at any time
of day: a hand-over at 23:59 on the promised date is on time, and one at 00:00 on the next day is
late. A shipment that is still out has no `delivered_at` (it is NULL). Every June promise has
passed by now, so a June shipment still out has missed it and **counts as late**.

A driver has a **perfect month** when they have **at least 5** shipments promised for June 2025
and **none of them is late**.

**Output columns**, in this order:

| Column | Meaning |
|---|---|
| `driver_id` | the driver |
| `full_name` | the driver's name, from `drivers` |
| `deliveries` | the number of the driver's shipments promised for June 2025 (an integer) |

Return one row per driver with a perfect month; if nobody has one, the result is empty. Order
the rows by `deliveries` descending, then by `driver_id` ascending (`ORDER BY deliveries DESC,
driver_id`).
