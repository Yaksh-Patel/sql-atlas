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
  - Step 3 is then a question about each assessed referral alone, measured from that one assessment's time and date. Match sessions on `referral_id`, never on `patient_id`, and count each referral once however many sessions qualify. Start the final count from `referrals` so every referral is counted at step 1.
  - "WHERE a.scheduled_at::date BETWEEN r.referred_on AND r.referred_on + 14, then MIN(a.scheduled_at) AS assessed_at per referral; a session counts when s.scheduled_at > assessed_at AND s.scheduled_at::date <= assessed_at::date + 28."
added: 2026-12-10
---

Willowbank Health's physiotherapy service promises referred patients an **assessment within 14
days** of the referral and **sessions starting within 28 days** of that assessment. The service
manager wants a monthly funnel of how many referrals got through each step, in order and on time.

- Each referral is tracked and counted on its own, even when a patient is referred more than
  once. An appointment belongs to the referral in its `referral_id`; one without a referral is
  ignored.
- Only appointments with status `completed` count, and only the visit types
  `physio_assessment` and `physio_session`.
- Days are calendar days, whatever the time of day.

For each referral, using only its own completed appointments:

1. **Referred**: every referral.
2. **Assessed in time**: it has a `physio_assessment` dated from the referral day to 14 days
   after it, both days included. The earliest of these is the referral's **assessment**; a later
   one never restarts the clock.
3. **Started in time**: it reached step 2 and has a `physio_session` strictly later than the
   assessment's time and dated at most 28 days after the assessment's date. A referral assessed
   late never reaches step 3, however soon its sessions followed. A session before the assessment
   doesn't count, but doesn't stop a later one from counting.

For example, a referral received on 3 March is assessed in time by an assessment on any day up
to 17 March, but not on 18 March. If it was assessed at 10:00 on 10 March, a session at 10:45
that day or at any time up to 7 April starts it in time; one at 09:00 on 10 March or on 8 April
does not.

A referral belongs to the calendar month of its `referred_on`, whenever its appointments took
place. For each referral month, count the referrals at each step.

| Column | Meaning |
|---|---|
| `referral_month` | the first day of the referral month, as a date, not a timestamp |
| `referrals` | referrals received that month (step 1) |
| `assessed_in_time` | how many of them reached step 2 |
| `started_in_time` | how many of them reached step 3 |
| `started_pct` | `started_in_time` as a percentage of `referrals`, rounded to 1 decimal place |

One row per month with at least one referral. Order by `referral_month`, earliest first.
