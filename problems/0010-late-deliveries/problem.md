---
id: 10
slug: late-deliveries
title: Late deliveries and days late
difficulty: easy
categories: [dates, nulls, filtering]
domain: logistics
ordered: false
hints:
  - "`promised_date` is a date and `delivered_at` is a timestamp. Compare like with like: if the date is turned into a timestamp, it becomes midnight at the start of the promised day."
  - Turn the delivery time into its calendar date, then compare that with `promised_date`. Count days late in calendar dates too, not in elapsed hours or day-of-month numbers.
  - "delivered_at::date > promised_date picks the late ones, and delivered_at::date - promised_date gives a whole number of days."
added: 2026-12-06
---

Tarnway Logistics promises every customer a delivery date. The service desk wants a list of the
shipments that missed it, and by how much.

In `shipments`, `promised_date` is a calendar date and `delivered_at` is the moment the parcel was
handed over. Shipments still in transit have no `delivered_at` (it is NULL); they are not part
of this report, however overdue they are.

A shipment is **late** when it was delivered on a calendar date after its promised date. Any
time on the promised date itself, up to 23:59:59, is on time; 00:00 on the next day is already
late. For example, a parcel promised for 30 January and handed over at 18:30 on 2 February is
3 days late.

| Column | Meaning |
|---|---|
| `shipment_id` | the shipment |
| `promised_date` | the date it was promised for |
| `delivered_at` | when it was delivered |
| `days_late` | calendar days from `promised_date` to the date of delivery, as a whole number (the day after the promised date is 1) |

One row per late shipment. Row order doesn't matter.
