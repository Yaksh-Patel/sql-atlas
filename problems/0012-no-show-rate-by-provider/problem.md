---
id: 12
slug: no-show-rate-by-provider
title: No-show rate by provider
difficulty: easy
categories: [aggregation, case-when]
domain: healthcare
ordered: false
hints:
  - Keep only finished appointments (completed or no_show) before you count anything.
  - Count the no-shows with COUNT(*) FILTER (WHERE …) or a CASE, then divide by the finished appointments. What type does COUNT return, and what is 1 / 3 in that type?
  - ROUND(100.0 * no_shows / finished, 1). The 100.0 makes the division numeric.
added: 2026-12-06
---

The operations team at Willowbank Health wants to know how many booked slots each clinician
loses to patients who don't turn up.

Every row of `appointments` has a `status`: `completed`, `no_show`, `cancelled`, or `scheduled`
(still in the future). A provider's **no-show rate** is the share of their *finished*
appointments, `completed` plus `no_show`, that were no-shows. Cancelled and still-scheduled
appointments are left out of the rate entirely: a cancellation frees the slot in advance, and a
future appointment has no outcome yet.

Report each provider's no-show rate as a **percentage rounded to 1 decimal place**: 1 no-show
out of 3 finished appointments is `33.3`. Round only the final percentage. A provider with no
finished appointments has no rate and is left out.

**Output columns**, in this order:

| Column | Meaning |
|---|---|
| `provider_id` | the provider |
| `no_show_pct` | no-shows as a percentage of the provider's finished appointments, rounded to 1 decimal place |

Return one row per provider with at least one completed or no-show appointment. Row order
doesn't matter.
