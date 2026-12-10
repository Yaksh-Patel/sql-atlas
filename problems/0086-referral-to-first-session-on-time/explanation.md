## Approach

A funnel where each step has a **deadline measured from the step before**. The safe way is to
pin each referral's steps down one at a time, and to carry forward a single anchor (the
assessment time) for the next step to be measured from.

1. **Only completed appointments, joined on `referral_id`.** Both are part of every step: a
   missed slot never counts, and an appointment belongs to one referral, not to the patient.
2. **Step 2, the assessment.** Join the assessments on `referral_id` and keep those dated from
   the referral day to 14 days after it. Both ends matter: the lower end throws out rows dated
   before the referral, the upper end is the promise. The earliest one that survives is the
   referral's assessment:

```sql
AND a.scheduled_at::date BETWEEN r.referred_on AND r.referred_on + 14
...
MIN(a.scheduled_at) AS assessed_at
```

   Casting to `date` first makes the window whole calendar days, so 16:30 on day 14 is in.
3. **Step 3, measured from that one assessment.** Join the sessions of each *assessed* referral
   and keep those strictly after the assessment and on a date at most 28 days after its date:

```sql
AND s.scheduled_at > a.assessed_at
AND s.scheduled_at::date <= a.assessed_at::date + 28
```

   `DISTINCT` (or `EXISTS`) turns several qualifying sessions into one started referral. Since
   this starts from the step-2 rows, a referral assessed late can never get here.
4. **Count per referral month.** Start from `referrals` and `LEFT JOIN` both step results, so
   every referral is counted at step 1. `COUNT(a.referral_id)` and `COUNT(s.referral_id)` count
   the referrals that matched; every month shown has at least one referral, so the percentage
   never divides by zero.

`LEFT JOIN LATERAL (… ORDER BY scheduled_at LIMIT 1)` is a neat way to fetch the assessment per
referral, and a filtered `MIN(...) FILTER (WHERE …)` followed by a `LEFT JOIN` to the sessions
and `BOOL_OR` does the same work in one row per referral.

## Common mistakes

- **Counting patients.** `COUNT(DISTINCT patient_id)` merges a patient's referrals. Each
  referral is its own journey with its own clock, so a patient referred twice in April is two
  referrals.
- **Ignoring `status`.** A no-show assessment on day 5 is not an assessment; nor is a cancelled
  session. Without the filter, missed slots meet the promises on the patient's behalf.
- **Timestamps against `date + 14`.** `scheduled_at <= referred_on + 14` compares with midnight
  at the *start* of day 14, so a 16:30 assessment on day 14 falls out. Compare dates with dates
  (`scheduled_at::date`), or use a half-open `< referred_on + 15`.
- **Only checking the deadline.** Without the lower bounds, an assessment dated before the
  referral counts (and becomes the anchor for step 3), and a session before the assessment counts
  as a start. "In order" is a condition in its own right.
- **Letting a repeat assessment restart the clock.** Pairing *any* in-time assessment with any
  session after it finds a session 26 days after the second assessment and calls it on time,
  although it is 35 days after the first. Reduce to one assessment per referral first.
- **Measuring step 3 on its own.** If started-in-time looks only at "a session within 28 days of
  the first assessment", a referral assessed on day 19 and seen on day 23 counts as started, even
  though it never reached step 2. Each step must build on the rows of the step before.

## In an interview

Ask (or state) three things before writing anything: the unit (referral or patient), where each
window starts (the previous step's *actual* time, and which one if there are several), and
whether the bounds are calendar days or 24-hour periods. Then build one row per referral with
its step times, and only aggregate at the end; that shape makes every rule a comparison on one
row and makes the funnel easy to check by hand.
