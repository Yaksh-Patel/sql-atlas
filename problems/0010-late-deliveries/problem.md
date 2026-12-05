---
id: 10
slug: late-deliveries
title: Late deliveries and days late
difficulty: easy
categories: [dates, nulls, filtering]
domain: logistics
ordered: false
hints:
  - promised_date is a date and delivered_at is a timestamp. Compare like with like.
  - Turn the delivery time into a calendar date with delivered_at::date, then compare it with promised_date.
  - Subtracting one date from another in Postgres gives a whole number of days.
added: 2026-12-06
---

Tarnway Logistics promises every customer a delivery date. The service desk wants a list of the
shipments that missed it, and by how much.

In the `shipments` table, `promised_date` is a calendar date and `delivered_at` is the moment the
parcel was handed over. A shipment is **on time** if it was delivered on or before its promised
date, at any time of day: a hand-over at 23:30 on the promised date is on time. It is **late** if
it was delivered on a later calendar date (from 00:00 on the day after).

Shipments still in transit have no `delivered_at` (it is NULL). They are not part of this report,
however overdue they are.

**Output columns**, in this order:

| Column | Meaning |
|---|---|
| `shipment_id` | the shipment |
| `promised_date` | the date it was promised for |
| `delivered_at` | when it was delivered |
| `days_late` | whole calendar days between `promised_date` and the date of delivery, as an integer (delivered the day after the promised date = 1) |

Return one row per late shipment. Row order doesn't matter.
