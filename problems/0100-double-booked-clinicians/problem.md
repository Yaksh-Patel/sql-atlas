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
  - Two slots overlap when each one starts strictly before the other one ends, so a slot ending at 09:30 and one starting at 09:30 don't clash. Keep only pairs where the first id is the smaller, so each pair appears once. The shared time runs from the later start to the earlier end.
  - "a.appointment_id < b.appointment_id AND a.scheduled_at < b.ends_at AND b.scheduled_at < a.ends_at, where ends_at = scheduled_at + duration_min * interval '1 minute'; the overlap is LEAST(a.ends_at, b.ends_at) - GREATEST(a.scheduled_at, b.scheduled_at)."
added: 2026-12-10
---

Willowbank Health's booking screen warns a receptionist about a clash, but the warning can be
clicked past, so over a busy month a few clinicians end up booked for two patients at once. The
scheduling team wants every clash listed, so each one can be checked and rebooked.

Each row of `appointments` is one booked slot. It occupies its clinician (`provider_id`) from
`scheduled_at` for `duration_min` minutes, up to but not including its end.

- Two appointments **clash** when they are with the same clinician and their slots share time. A
  slot inside a longer one clashes, and so do two slots booked for the same time. Back-to-back
  slots (one ends at 09:30, the next starts at 09:30) don't.
- **Cancelled** appointments hold no time and never clash. Every other status does.
- Ids follow the order the bookings were made, not the time of day, so the higher id can start
  earlier.

For example, appointment 812 at 10:40 for 30 minutes and appointment 815 at 10:20 for 45 minutes,
with the same clinician, clash for 25 minutes (10:40 to 11:05).

List every clashing pair of appointments.

| Column | Meaning |
|---|---|
| `provider_id` | the clinician |
| `appointment_id` | the smaller appointment id of the two |
| `other_appointment_id` | the larger appointment id of the two |
| `overlap_minutes` | how many minutes the two slots share, as a whole number |

One row per clashing pair, each pair once: three appointments that all overlap give three rows,
and if nothing clashes there are no rows. Order by `provider_id`, then `appointment_id`, then
`other_appointment_id`.
