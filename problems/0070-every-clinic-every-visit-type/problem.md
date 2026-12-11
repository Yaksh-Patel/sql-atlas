---
id: 70
slug: every-clinic-every-visit-type
title: Every clinic, every visit type
difficulty: easy
categories: [joins, aggregation]
domain: healthcare
ordered: false
hints:
  - "The answer has one row per clinic per active visit type, whether or not anything happened. Build that grid first from the two small tables; the appointments only fill it in."
  - "Attach the appointments to the grid so that empty cells survive. Conditions about which appointments count (status, month) belong in the join condition; applied after the join they throw the empty cells away. Then count a column from `appointments`, not rows."
  - "FROM clinics c CROSS JOIN visit_types v LEFT JOIN appointments a ON a.clinic_id = c.clinic_id AND a.visit_type = v.visit_type AND …, then COUNT(a.appointment_id)."
added: 2026-12-10
---

Willowbank Health's operations team wants a grid of how busy each clinic was in March 2025, to
plan next quarter's rotas. Gaps matter as much as numbers.

A **completed March visit** is an appointment whose `status` is `completed` and whose
`scheduled_at` is from 00:00 on 1 March 2025 up to, but not including, 00:00 on 1 April 2025. The
grid covers every clinic in `clinics` and every visit type whose `is_active` is true; withdrawn
types are left out entirely, even if they had visits in March.

For example, a clinic whose only dental check-up in March was a no-show, and whose physiotherapy
visit was completed on 27 February, shows 0 for both.

| Column | Meaning |
|---|---|
| `clinic_id` | the clinic |
| `visit_type` | the visit type, as in `visit_types` |
| `completed_visits` | its completed March visits of that type at that clinic; 0 when there were none |

One row per clinic per active visit type: 3 clinics and 4 active types give 12 rows. Row order
doesn't matter.
