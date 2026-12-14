---
id: 112
slug: patients-always-back-within-30-days
title: Patients always back within 30 days
difficulty: medium
categories: [lag-lead, having, dates]
domain: healthcare
ordered: false
hints:
  - "Put each patient's completed visits in time order and work out, for every visit after their first, how many calendar days it came after the one before. Then judge each patient on all of their gaps together."
  - "\"Every gap is 30 days or less\" is the same as \"the longest gap is 30 days or less\". A patient with one visit has no gaps at all, so nothing can fail the test; make sure they still don't pass. Subtracting one date from another gives a whole number of days."
  - "scheduled_at::date - LAG(scheduled_at::date) OVER (PARTITION BY patient_id ORDER BY scheduled_at) AS gap_days, then GROUP BY patient_id HAVING COUNT(*) >= 2 AND MAX(gap_days) <= 30."
added: 2026-12-14
---

Willowbank Health's patient-experience team is forming a feedback panel of its steadiest
patients: people who, once they started coming, never let more than a month go by before their
next visit.

Only completed appointments (`status` is `completed`) are **visits**. No-shows, cancellations
and appointments still marked `scheduled` are ignored, whatever their dates. A visit's day is the
date of its `scheduled_at`, whatever the time. Appointment ids don't follow time order.

The **gap** before a visit is the number of calendar days from the patient's previous visit day
to its day. A patient qualifies with **at least two** visits and **every** gap **30 days or
less**. Two visits on the same day are two visits, 0 days apart. A patient with one visit has no
gap and doesn't qualify.

For example, visits at 09:00 on 3 March, 16:30 on 2 April and 08:15 on 2 May qualify: both gaps
are 30 days. Visits on 3, 8 and 18 March and 2 May (gaps of 5, 10 and 45 days) don't, and
neither do visits on 3 March and 3 April (31 days).

| Column | Meaning |
|---|---|
| `patient_id` | a qualifying patient |
| `visits` | how many visits they have, same-day visits counted separately |

One row per qualifying patient. Row order doesn't matter.
