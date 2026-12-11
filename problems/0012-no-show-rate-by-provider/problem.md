---
id: 12
slug: no-show-rate-by-provider
title: No-show rate by provider
difficulty: easy
categories: [aggregation, case-when]
domain: healthcare
ordered: false
hints:
  - Keep only finished appointments (`completed` or `no_show`) before you count anything. Filter on the statuses you want, not on the one you don't.
  - "Count the no-shows and divide by the finished appointments. Counts are whole numbers, and Postgres divides whole numbers in whole numbers: 1 over 3 is 0. Round once, at the end, on the percentage."
  - "ROUND(100.0 * COUNT(*) FILTER (WHERE status = 'no_show') / COUNT(*), 1). The 100.0 makes the division numeric."
added: 2026-12-06
---

The operations team at Willowbank Health wants to know how many booked slots each clinician loses
to patients who don't turn up.

Each row of `appointments` has a `status`: `completed`, `no_show`, `cancelled`, or `scheduled`
(still in the future). Only `completed` and `no_show` appointments are **finished**; a
cancellation frees the slot in advance, and a future appointment has no outcome yet.

A provider's **no-show rate** is their no-shows as a percentage of their finished appointments,
rounded to 1 decimal place. For example, 1 no-show out of 3 finished appointments is 33.3, and
1 out of 16 (6.25) is 6.3. A provider with finished appointments but no no-shows has a rate of
0; a provider with no finished appointments has no rate and is left out.

| Column | Meaning |
|---|---|
| `provider_id` | the provider |
| `no_show_pct` | the no-show rate, rounded to 1 decimal place |

One row per provider with at least one finished appointment. Row order doesn't matter.
