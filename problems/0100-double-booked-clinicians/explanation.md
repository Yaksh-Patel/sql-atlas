## Approach

Finding clashes means comparing every appointment with every other one of the same clinician,
which is a **self-join**: `appointments a JOIN appointments b ON b.provider_id = a.provider_id`.
Three conditions then do the work.

1. **Drop cancelled slots first**, on both sides. Doing it in a CTE (or in `WHERE` for both
   `a` and `b`) makes sure neither half of a pair is cancelled.
2. **Each pair once.** `a.appointment_id < b.appointment_id` keeps the pair in one orientation
   and also stops a slot from being paired with itself.
3. **The overlap test.** Two half-open intervals overlap exactly when each starts before the
   other ends:

```sql
AND a.starts_at < b.ends_at
AND b.starts_at < a.ends_at
```

   This one test covers every shape: a part overlap from either side, one slot inside another,
   and two identical slots. It doesn't care which slot starts first, which matters because the
   ids don't follow the time of day. The strict `<` is what keeps back-to-back slots apart.

The shared time runs from the later start to the earlier end, `LEAST(a.ends_at, b.ends_at) -
GREATEST(a.starts_at, b.starts_at)`, an interval that `EXTRACT(EPOCH FROM …) / 60` turns into
minutes.

Postgres also has this built in. `(start1, length1) OVERLAPS (start2, length2)` treats each period
as half-open, so touching slots don't overlap. Or turn each slot into a `tsrange` (half-open,
`[)`, by default) and join on `a.slot && b.slot`; the intersection `a.slot * b.slot` is then the
shared range.

## Common mistakes

- **`<>` instead of `<` on the ids.** `a.appointment_id <> b.appointment_id` excludes the slot
  paired with itself but keeps both (5001, 5002) and (5002, 5001), so every clash is listed twice.
- **`<=` in the overlap test.** With closed intervals, a slot ending at 09:30 "meets" one starting
  at 09:30, and every back-to-back pair comes out as a clash of 0 minutes.
- **Cancelled slots removed on one side only.** `WHERE a.status <> 'cancelled'` still lets `b` be
  cancelled, so a live slot clashes with a cancelled one whenever the cancelled one has the
  higher id.
- **Checking only that `b` starts inside `a`.** `b.starts_at >= a.starts_at AND b.starts_at <
  a.ends_at` is half of the test. Combined with `a.appointment_id < b.appointment_id`, it misses
  every clash where the later booking starts first, such as a long session booked after the short
  slots inside it.
- **Same start time only.** Comparing `a.scheduled_at = b.scheduled_at` finds the obvious
  double bookings and misses slots that overlap part of the way.
- **The shorter slot as the overlap.** `LEAST(a.duration_min, b.duration_min)` is right when one
  slot lies inside the other, but a 30-minute slot at 09:00 and another at 09:15 share 15
  minutes, not 30.

## In an interview

Say the overlap rule out loud before writing it: "each starts before the other ends". It is the
one-line answer interviewers look for, and it avoids listing the four cases. Then ask whether
touching intervals count; the answer decides `<` or `<=`. On a large table, mention that the
self-join only compares rows within one clinician (and could be cut to one day), and that a
GiST index on a `tsrange` or an exclusion constraint is how Postgres stops clashes from being
booked at all.
