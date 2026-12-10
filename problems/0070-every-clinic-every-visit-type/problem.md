---
id: 70
slug: every-clinic-every-visit-type
title: Every clinic, every visit type
difficulty: easy
categories: [joins, aggregation]
domain: healthcare
ordered: false
hints:
  - The answer has one row per clinic per offered visit type, whether or not anything happened. Build that grid first from the two small tables; the appointments only fill it in.
  - LEFT JOIN the appointments onto the grid. Conditions about which appointments count (status, month) belong in the ON clause; in WHERE they would throw away the empty cells. Then count a column from appointments, not rows.
  - "FROM clinics c CROSS JOIN visit_types v LEFT JOIN appointments a ON a.clinic_id = c.clinic_id AND a.visit_type = v.visit_type AND …, then COUNT(a.appointment_id)."
added: 2026-12-10
---

Willowbank Health's operations team is planning next quarter's rotas and wants a grid of how
busy each clinic was in **March 2025**: for every clinic, how many visits of each kind it
completed. Gaps matter as much as numbers here, so a clinic that saw no physiotherapy visits must
still show physiotherapy, with `0`.

- `clinics` lists the clinics.
- `visit_types` lists the kinds of visit Willowbank books, such as `gp_checkup` or
  `dental_hygiene`. `is_active` is false for a kind that has been withdrawn; the old
  appointments of a withdrawn kind stay in the data.
- `appointments` has one row per booked appointment, at one clinic, of one visit type, with a
  `status` of `completed`, `no_show`, `cancelled` or `scheduled`.

A **completed visit** is an appointment whose `status` is `completed`. It belongs to March 2025
if its `scheduled_at` falls in March: from `2025-03-01 00:00:00` up to but not including
`2025-04-01 00:00:00`. Appointments with any other status, or scheduled in another month, are
not counted.

The grid covers **every clinic** in `clinics` and **every active visit type** (`is_active` is
true). Withdrawn visit types are left out of the grid entirely, even if they still had visits in
March.

**Output columns**, in this order:

| Column | Meaning |
|---|---|
| `clinic_id` | the clinic |
| `visit_type` | the visit type, as in `visit_types` |
| `completed_visits` | the number of completed March 2025 visits of that type at that clinic (an integer; `0` when there were none) |

Return one row per clinic per active visit type: 3 clinics and 4 active visit types give 12
rows. Row order doesn't matter.
