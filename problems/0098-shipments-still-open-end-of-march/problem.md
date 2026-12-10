---
id: 98
slug: shipments-still-open-end-of-march
title: Shipments still open at the end of March
difficulty: easy
categories: [filtering, nulls, dates]
domain: logistics
ordered: true
hints:
  - "Two conditions: the pickup falls in March 2025, and the shipment isn't delivered. Think about what each one does with the awkward rows, a status that is NULL and a pickup late on 31 March."
  - "`status <> 'delivered'` is not true when `status` is NULL; it is unknown, and `WHERE` keeps only rows where the condition is true. And a date written as `'2025-03-31'` next to a timestamp means 31 March at 00:00:00."
  - "Use a half-open range, `picked_up_at >= '2025-03-01' AND picked_up_at < '2025-04-01'`, and `(status IS NULL OR status <> 'delivered')`, with the brackets."
added: 2026-12-10
---

At the start of April, Tarnway Logistics reviews every shipment that was **picked up in March
2025** and still isn't delivered, so the depots can chase them before the month is closed.

In `shipments`, `picked_up_at` is the moment the shipment was collected (a `timestamp`, read as
UTC), and `status` is its latest tracking status: `in_transit`, `held_at_depot`,
`out_for_delivery` or `delivered`. Scanners upload in batches, so a shipment whose first tracking
scan hasn't been uploaded yet has **no status at all** (`status` is NULL).

- **Picked up in March 2025** means from 00:00:00 on 1 March 2025 up to the end of 31 March 2025,
  every time of day included. A pickup at exactly 00:00:00 on 1 April belongs to April. March of
  any other year doesn't count.
- A shipment is **open** unless its status is `delivered`. A shipment with a NULL status is open.

For example, a parcel collected at 19:35 on 31 March 2025 that has no tracking scan yet is on the
list.

**Output columns**, in this order:

| Column | Meaning |
|---|---|
| `shipment_id` | the shipment |
| `origin_depot_id` | the depot that collected it |
| `picked_up_at` | when it was picked up, as in the table (a `timestamp`) |
| `status` | its status, as in the table (NULL when it has none yet) |

Return one row per open shipment picked up in March 2025. Shipment ids are given out when a
shipment is booked, and shipments aren't always collected in booking order. Order the rows by
pickup time, then by shipment id (`ORDER BY picked_up_at, shipment_id`).
