---
id: 65
slug: ward-occupancy-at-shift-change
title: Ward occupancy at each shift change
difficulty: hard
categories: [joins, dates, nulls]
domain: healthcare
ordered: false
hints:
  - "Build the list of moments first: each shift change is 8 hours after the one before, from 07:00 on the first day to 23:00 on the last. Pair every moment with every ward before you look at a single stay."
  - "Then attach the stays that cover each moment, keeping the pairs that match none. A stay covers a moment when it began at or before it and ends after it, or hasn't ended. Count a column from the stays rather than rows, so an empty ward gets 0."
  - "generate_series(p.first_day + time '07:00', p.last_day + time '23:00', interval '8 hours') gives the timestamps; LEFT JOIN stays ON s.admitted_at <= t AND (s.discharged_at > t OR s.discharged_at IS NULL)."
added: 2026-12-09
---

Willowbank Health's inpatient nurses hand over to the next shift three times a day, at 07:00,
15:00 and 23:00. The unit manager wants to know how many patients were on each ward at every
handover in a period, to check the staffing rota against it.

`stays` has one row per patient per spell on one ward; `discharged_at` is blank (NULL) while the
patient is still there. A patient **moved** to another ward gets a new stay there that begins at
the moment the old one ends, and a patient's stays never overlap. `report_period` has one row:
the period runs from `first_day` to `last_day`, both included, and its shift changes are 07:00,
15:00 and 23:00 on each of those days. All times are local, with no time zone.

A patient is **on the ward** at a shift change when their stay began at or before it and ends
after it, or hasn't ended. For example, at a 15:00 handover, a patient admitted at exactly 15:00
counts, one discharged at exactly 15:00 doesn't, and one moved from Larch to Rowan at exactly
15:00 counts once, on Rowan.

| Column | Meaning |
|---|---|
| `ward_id` | the ward |
| `shift_at` | the shift change, as a timestamp without time zone, such as `2025-03-03 07:00:00` |
| `patients` | how many patients were on the ward at that moment |

One row per ward in `wards` per shift change in the period, with 0 when nobody was on the ward:
a two-day period gives six rows per ward. Row order doesn't matter.
