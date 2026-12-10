---
id: 65
slug: ward-occupancy-at-shift-change
title: Ward occupancy at each shift change
difficulty: hard
categories: [joins, dates, nulls]
domain: healthcare
ordered: false
hints:
  - Build the list of moments first. Each shift change is 8 hours after the one before, from 07:00 on the first day to 23:00 on the last. Cross join those with the wards, so every pair exists before you look at a single stay.
  - Then LEFT JOIN the stays that cover each moment. A stay covers t when it began at or before t and ends after t, or hasn't ended. Count a column from stays rather than rows, so a ward with nobody on it gets 0.
  - "generate_series(p.first_day + time '07:00', p.last_day + time '23:00', interval '8 hours') gives timestamps; join on s.admitted_at <= t AND (s.discharged_at > t OR s.discharged_at IS NULL)."
added: 2026-12-09
---

Willowbank Health's inpatient unit has a handful of wards. The nurses hand over to the next shift
three times a day, at **07:00, 15:00 and 23:00**, and the unit manager wants to know how many
patients were on each ward at every handover in a period, to check the staffing rota against it.

- `wards` lists the wards.
- `stays` has one row per patient per spell on one ward, from `admitted_at` to `discharged_at`.
  `discharged_at` is NULL while the patient is still on the ward. A patient **moved** to
  another ward gets a new stay there: the old stay ends at the same moment the new one begins.
  A patient's stays never overlap, so each stay that covers a moment is one patient.
- `report_period` has exactly one row: `first_day` and `last_day` (both `date`, with
  `first_day <= last_day`). The period includes both days. Its shift changes are 07:00, 15:00
  and 23:00 on every day from `first_day` to `last_day`.

All times are the unit's local time, as plain `timestamp`s.

A patient is **on the ward at moment `t`** when their stay began at or before `t` and ends after
`t` (or hasn't ended):

```
admitted_at <= t  and  (discharged_at > t  or  discharged_at is NULL)
```

So a patient admitted at exactly 15:00 counts at the 15:00 handover; one discharged, or moved to
another ward, at exactly 15:00 doesn't. A patient moved at a handover counts once, on their new
ward.

**Output columns**, in this order:

| Column | Meaning |
|---|---|
| `ward_id` | the ward |
| `shift_at` | the moment of the shift change, a `timestamp` (without time zone), such as `2025-03-03 07:00:00` |
| `patients` | how many patients were on the ward at that moment (an integer) |

Return **one row per ward in `wards` per shift change in the period**, including those with
nobody on the ward (`patients` = `0`). A period of two days gives six rows per ward. Row order
doesn't matter.
