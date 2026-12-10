---
id: 100
slug: double-booked-clinicians
title: Double-booked clinicians
difficulty: medium
categories: [self-joins, dates]
domain: healthcare
ordered: true
hints:
  - Join `appointments` to itself, pairing each appointment with the other appointments of the same clinician. Leave cancelled appointments out of both sides before you pair them.
  - Two slots overlap when each one starts before the other one ends. Use strict `<`, so a slot ending at 09:30 and one starting at 09:30 don't clash, and keep only pairs where the first id is the smaller, so each pair appears once.
  - "With ends_at = scheduled_at + duration_min * interval '1 minute': a.appointment_id < b.appointment_id AND a.scheduled_at < b.ends_at AND b.scheduled_at < a.ends_at. The shared time runs from the later start to the earlier end: LEAST(a.ends_at, b.ends_at) - GREATEST(a.scheduled_at, b.scheduled_at)."
added: 2026-12-10
---

Willowbank Health's booking screens warn a receptionist about a clash, but the warning can be
clicked past, and over a busy month a few clinicians end up booked for two patients at once.
The scheduling team wants a list of every clash, so each one can be checked and rebooked.

Each row of `appointments` is one booked slot. A slot occupies its clinician (`provider_id`) from
`scheduled_at` for `duration_min` minutes, as a **half-open** interval: a 09:00 slot of 30
minutes covers 09:00 up to, but not including, 09:30.

- Two appointments **clash** when they are with the same clinician and their slots share at
  least one minute. One slot inside a longer one clashes; two bookings for exactly the same
  time clash.
- Slots that are **back to back** (one ends at 09:30, the next starts at 09:30) don't clash.
- **Cancelled** appointments hold no time and never clash. Every other status (`scheduled`,
  `completed`, `no_show`) does.
- Appointment ids follow the order the bookings were made, not the time of day, so the
  appointment with the higher id can start earlier.

For example, with clinician 101 booked at 09:00 for 30 minutes (appointment 5001) and at 09:15
for 30 minutes (appointment 5002), the two clash for 15 minutes (09:15 to 09:30).

**Output columns**, in this order:

| Column | Meaning |
|---|---|
| `provider_id` | the clinician |
| `appointment_id` | the smaller appointment id of the two |
| `other_appointment_id` | the larger appointment id of the two |
| `overlap_minutes` | how many minutes the two slots share, as an integer |

Return one row per clashing pair, each pair once (three appointments that all overlap give
three rows). If nothing clashes, return no rows. Order the rows by `provider_id`, then
`appointment_id`, then `other_appointment_id`.
