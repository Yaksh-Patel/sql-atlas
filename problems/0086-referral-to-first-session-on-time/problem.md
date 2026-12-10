---
id: 86
slug: referral-to-first-session-on-time
title: Referral to first session, in order and on time
difficulty: hard
categories: [funnels, dates, ctes, joins]
domain: healthcare
ordered: true
hints:
  - Work one referral at a time, and only with the completed appointments booked under that referral. First find each referral's assessment, the earliest completed `physio_assessment` dated from the referral day to 14 days after it. Referrals without one stop at step 1.
  - Step 3 is then a question about each assessed referral alone, measured from that one assessment's time and date. Join the sessions on `referral_id` (never on `patient_id`), keep those strictly after the assessment and dated at most 28 days after its date, and count each referral once. LEFT JOIN both results back onto `referrals` so every referral is counted at step 1.
  - "WHERE a.scheduled_at::date BETWEEN r.referred_on AND r.referred_on + 14, then MIN(a.scheduled_at) AS assessed_at per referral; a session counts when s.scheduled_at > assessed_at AND s.scheduled_at::date <= assessed_at::date + 28."
added: 2026-12-10
---

Willowbank Health's physiotherapy service makes two promises to referred patients: they will be
**assessed within 14 days** of the referral arriving, and their **sessions will start within 28
days** of that assessment. The service manager wants a monthly funnel of how many referrals got
through each step, in order and on time.

- `referrals` has one row per referral, with `referred_on`, the day it was received. A patient
  can be referred more than once; **each referral is tracked and counted separately**.
- `appointments` has the appointments. `referral_id` is the referral an appointment was booked
  under; appointments with a NULL `referral_id` were booked without a referral and are ignored,
  as is every appointment whose `visit_type` is not `physio_assessment` or `physio_session`.
- Only appointments with `status = 'completed'` count. A `cancelled`, `no_show` or `scheduled`
  (not happened yet) appointment never counts for anything.
- Days are **calendar days**, compared on `scheduled_at::date`, whatever the time of day.

For each referral, using only the completed appointments booked under **that** referral:

1. **Referred**: every referral reaches this step.
2. **Assessed in time**: it has a completed `physio_assessment` dated **on or after**
   `referred_on` and **at most 14 days after** it. Referred on 3 March, an assessment at any time
   from 3 March to 17 March counts; one on 18 March does not, and one dated before 3 March is a
   recording error that never counts. The referral's **assessment** is the earliest of these by
   `scheduled_at`. A later repeat assessment doesn't restart the clock.
3. **Started in time**: it was assessed in time (step 2) **and** has a completed
   `physio_session` scheduled **strictly after** the assessment's `scheduled_at` and dated **at
   most 28 days after** the assessment's date. Assessed at 10:00 on 10 March, a session at 10:45
   that day counts, and so does one at any time up to 7 April; one at 09:00 on 10 March, or any
   earlier, doesn't, and nor does one on 8 April. A session before the assessment doesn't count,
   but doesn't stop a later one from counting. A referral whose assessment was late is never
   started in time, however soon its sessions followed.

A referral belongs to the calendar month of its `referred_on`, whenever its appointments took
place: an assessment in April for a referral of 28 March counts towards March.

**Output columns**, in this order:

| Column | Meaning |
|---|---|
| `referral_month` | the first day of the referral month, as a `date` (`2025-03-01`) |
| `referrals` | the number of referrals received that month (step 1) |
| `assessed_in_time` | how many of them reached step 2 |
| `started_in_time` | how many of them reached step 3 |
| `started_pct` | `ROUND(100.0 * started_in_time / referrals, 1)`, a `numeric` with one decimal (`66.7`, `0.0`) |

Return one row per month with at least one referral, earliest first (`ORDER BY referral_month`).
Months with no referrals have no row.
