---
id: 28
slug: rebooked-after-no-show
title: Rebooked after a no-show
difficulty: medium
categories: [self-joins, dates]
domain: healthcare
ordered: false
hints:
  - Join appointments to itself, once as the missed appointment and once as the possible follow-up. Which columns must match, and how must the two times compare?
  - "The window is in calendar days, so compare dates for it (f.scheduled_at::date <= m.scheduled_at::date + 14), while 'later' compares the full timestamps."
  - A no-show can have several follow-ups in the window. Keep the first with ROW_NUMBER() OVER (PARTITION BY the missed appointment ORDER BY f.scheduled_at, f.appointment_id), or DISTINCT ON.
added: 2026-12-06
---

When a patient misses an appointment, the front desk at Willowbank Health tries to get them back
in to see the same clinician. The patient-care team wants to know which missed appointments were
followed up quickly, and how quickly.

A **missed appointment** is a row of `appointments` with `status = 'no_show'`. Its **rebooking**
is the first later appointment that:

- is for the same `patient_id` **and** the same `provider_id`;
- is not `cancelled` (a `completed`, `scheduled` or even another `no_show` appointment counts);
- is scheduled strictly after the missed slot (`scheduled_at` later than the missed
  appointment's), so a later slot on the same day counts, but the missed appointment itself and
  anything before it never do;
- falls **within 14 days**: its calendar date is at most 14 days after the missed slot's date.
  Missed on 6 January, any time on 20 January is inside the window, 21 January is not.

When the appointment was booked doesn't matter, only when it is scheduled. If several
appointments qualify, the rebooking is the one with the earliest `scheduled_at`; if two share that
time, the one with the lower `appointment_id`. A follow-up that was itself a no-show is also a
missed appointment in its own right, with its own row if it was rebooked in turn.

**Output columns**, in this order:

| Column | Meaning |
|---|---|
| `missed_appointment_id` | the no-show |
| `patient_id` | the patient |
| `provider_id` | the provider of both appointments |
| `rebooked_appointment_id` | the first qualifying later appointment |
| `days_later` | whole calendar days from the missed slot's date to the rebooking's date, as an integer (`0` for a later slot the same day) |

Return one row per missed appointment that has a rebooking; missed appointments without one are
left out. Row order doesn't matter.
