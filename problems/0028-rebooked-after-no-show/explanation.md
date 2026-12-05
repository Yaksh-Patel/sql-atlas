## Approach

Join `appointments` to itself: `m` is the no-show, `f` a candidate follow-up. The join condition
carries every rule in the statement: same patient, same provider, not cancelled, strictly later,
and no more than 14 calendar days on:

```sql
AND f.scheduled_at > m.scheduled_at
AND f.scheduled_at::date <= m.scheduled_at::date + 14
```

"After" compares full timestamps, so a later slot the same day qualifies while the no-show itself
(equal, not greater) does not. The window compares *dates*, so the whole of day 14 is inside it.
Subtracting the dates gives `days_later` as an integer.

The join can find several follow-ups for one no-show, so number them and keep the first:

```sql
ROW_NUMBER() OVER (PARTITION BY m.appointment_id ORDER BY f.scheduled_at, f.appointment_id)
```

`DISTINCT ON (m.appointment_id)` with the same `ORDER BY`, or a `LATERAL` subquery with
`LIMIT 1`, does the same job.

## Common mistakes

- **Matching on the patient only.** A visit to a different clinician is not a rebooking of the
  missed one; `provider_id` must match too.
- **Only an upper bound.** `f.scheduled_at::date <= m.scheduled_at::date + 14` on its own also
  admits appointments *before* the no-show, and as the earliest they win the "first" slot.
- **Every follow-up.** Without keeping only the first, a patient who came back three times in the
  fortnight produces three rows for one missed appointment.
- **`+ INTERVAL '14 days'` on the timestamp.** That ends the window at the missed slot's time of
  day on day 14, so a 15:30 follow-up after a 09:00 no-show is lost.
- **Matching the no-show to itself.** Comparing dates with `>=` to let same-day slots in also lets
  the missed appointment match its own row, so every no-show looks rebooked on day 0.
- **The lowest id as the first.** Ids follow the order appointments were booked, not the order of
  the slots: an appointment booked weeks ago can sit later in the diary than one booked yesterday.

## In an interview

In a self-join, say out loud which copy is which (`m` for missed, `f` for follow-up) and list the
conditions that tie them together before writing the query. Then ask how the window is measured:
calendar days or elapsed time? The two disagree only at the edges, which is exactly where tests
look.
