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
  - Comparing a NULL status with `delivered` gives neither true nor false but unknown, and a filter keeps only rows where its condition is true, so the NULL rows must be let in by name. And a bare date such as 31 March, set against a timestamp, means 31 March at 00:00:00.
  - "Use a half-open range, picked_up_at >= '2025-03-01' AND picked_up_at < '2025-04-01', and (status IS NULL OR status <> 'delivered'), with the brackets."
added: 2026-12-10
---

At the start of April, Tarnway Logistics reviews every shipment that was **picked up in March
2025** and still isn't delivered, so the depots can chase them before the month is closed.

In `shipments`, `status` is the latest tracking status. Scanners upload in batches, so a shipment
whose first tracking scan hasn't arrived yet has a blank (NULL) status.

- **Picked up in March 2025** means from 00:00 on 1 March 2025 up to, but not including, 00:00
  on 1 April 2025. March of other years doesn't count.
- A shipment is **open** unless its status is `delivered`. One with no status yet is open.

For example, a parcel collected at 22:50 on 31 March 2025 with no scan yet is on the list; one
collected at exactly 00:00 on 1 April is not.

List the open shipments picked up in March 2025.

| Column | Meaning |
|---|---|
| `shipment_id` | the shipment |
| `origin_depot_id` | the depot that collected it |
| `picked_up_at` | when it was picked up, as in the table (a timestamp) |
| `status` | its status, as in the table; blank (NULL) when it has none yet |

One row per open shipment picked up in March 2025. Order by `picked_up_at`, earliest first, then
by `shipment_id`.
