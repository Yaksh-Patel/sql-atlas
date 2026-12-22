## Approach

All three groups depend on one number: how many days ago the patient's previous visit day was. Work
that out once, and the report is a conditional count.

1. **One row per patient per day.** `SELECT DISTINCT patient_id, scheduled_at::date` over the
   completed appointments, with no date filter yet.
2. **Look back one row.**

```sql
visit_day - LAG(visit_day) OVER (PARTITION BY patient_id ORDER BY visit_day) AS days_since
```

3. **Keep the twelve weeks, then count.** `days_since` is NULL for a first visit, 180 or more for a
   return and smaller for a regular visit, so three `COUNT(*) FILTER (WHERE …)` cover every row
   exactly once. `date_trunc('week', …)` gives the Monday.

The order of steps 2 and 3 is the heart of the problem. `WHERE` runs before window functions in the
same query, so filtering the dates in the step that calls `LAG` hides everything before 6 January
from it. That is why the filter sits one level up, after the gaps are known.

`visit_day` is a date, so `BETWEEN` two dates includes the whole of Sunday 30 March.

## Common mistakes

- **Filtering the weeks first.** Every patient's first visit inside the report then looks like
  their first ever: old patients count as new, and most returns disappear.
- **Not collapsing the day.** Someone who sees the physiotherapist and then the dentist on their
  first day gets a first visit and a regular visit 0 days later.
- **`> 180`.** "180 or more" includes exactly 180.
- **Gaps between timestamps.** 16:00 on 10 July to 09:00 on 6 January is 179 days and 17 hours, but
  180 calendar days. Subtract dates.
- **Six calendar months.** Six months can be 181 to 184 days, so `prev + INTERVAL '6 months'` misses
  returns at exactly 180.
- **Measuring from the first visit.** A patient who comes every month has a first visit long ago,
  yet is never away.
- **Counting every booking.** A no-show in the middle of a long break is not a visit and doesn't
  shorten it.
- **Counting patients instead of visit days.** A new patient who comes on Monday and Thursday is one
  first visit and one regular visit that week.
- **Forgetting NULL.** `days_since < 180` is unknown for a first visit, which is what we want here.
  Written as an `ELSE` branch or `NOT (days_since >= 180)`, check where the NULLs go.

## In an interview

Say that the three groups don't overlap and leave nothing out, and offer the check: the three
counts add up to the number of visit days in the week. Then ask how far back the data goes. "First"
only means first in the data, so if the history starts in 2024, a patient last seen in 2019 looks
new.
