---
id: 28
slug: rebooked-after-no-show
title: Rebooked after a no-show
difficulty: medium
categories: [self-joins, dates]
domain: healthcare
ordered: false
hints:
  - Join `appointments` to itself, once as the missed appointment and once as a possible follow-up. List what must match between the two, and how their times must compare.
  - The window is counted in calendar days, so compare the two dates for it, while "later" compares the full timestamps. Several follow-ups can qualify, so number them for each no-show and keep the first.
  - "`f.scheduled_at::date <= m.scheduled_at::date + 14`, and `ROW_NUMBER() OVER (PARTITION BY m.appointment_id ORDER BY f.scheduled_at, f.appointment_id)` to keep row 1."
added: 2026-12-06
---

When a patient misses an appointment, the front desk at Willowbank Health tries to get them back
in with the same clinician. The patient-care team wants to know which missed appointments were
followed up quickly, and how quickly.

A **missed appointment** is one with status `no_show`. Its **rebooking** is the first later
appointment that:

- has the same `patient_id` and the same `provider_id`;
- is not `cancelled` (any other status counts, even another `no_show`);
- has a `scheduled_at` strictly after the missed one's, so a later slot the same day counts;
- falls on a calendar date at most 14 days after the missed slot's date. Missed at 09:00 on
  6 January, a 15:30 slot on 20 January is inside the window (`days_later` 14); 21 January is not.

The first is the one with the earliest `scheduled_at`, then the lower `appointment_id` on a tie.
A rebooking that was itself a no-show is a missed appointment in its own right.

Find the rebooking of each missed appointment.

| Column | Meaning |
|---|---|
| `missed_appointment_id` | the no-show |
| `patient_id` | the patient |
| `provider_id` | the provider of both appointments |
| `rebooked_appointment_id` | its rebooking |
| `days_later` | whole calendar days from the missed slot's date to the rebooking's date (0 for a later slot the same day) |

One row per missed appointment that has a rebooking; the rest are left out. Row order doesn't
matter.
