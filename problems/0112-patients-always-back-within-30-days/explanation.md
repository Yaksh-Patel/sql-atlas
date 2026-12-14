## Approach

The question is about **every** gap, so work it out in two steps: first one gap per visit, then
one verdict per patient over all of their gaps.

Keep only completed appointments, then put each patient's visits in time order and subtract the
previous visit's date from this one's:

```sql
scheduled_at::date
  - LAG(scheduled_at::date) OVER (PARTITION BY patient_id ORDER BY scheduled_at) AS gap_days
```

Subtracting one date from another gives a whole number of calendar days, so the time of day
can't push a 30-day gap to "30 days and 7 hours". A patient's first visit has no previous one,
and its `gap_days` is NULL. Two visits on the same day are two rows with a gap of 0 between them.

"Every gap is at most 30" is the same as "the longest gap is at most 30", so one group per
patient and one `HAVING` does it:

```sql
HAVING COUNT(*) >= 2
   AND MAX(gap_days) <= 30
```

`MAX` ignores the first visit's NULL. For a patient with one visit every gap is NULL, so
`MAX(gap_days)` is NULL, `NULL <= 30` is unknown, and `HAVING` drops the group: the second test
alone already gets the one-visit patients right. The `COUNT(*) >= 2` is still worth writing. It
states the rule instead of leaning on NULL behaviour, and it keeps the query right if someone
later replaces the NULL with a default (`COALESCE(MAX(gap_days), 0)`, or a third argument to
`LAG`), which would quietly let every one-visit patient in.

Visits that share a timestamp can come out of `ORDER BY scheduled_at` in either order, but their
dates are equal, so the gaps are the same whichever comes first.

The same test without window functions: a patient fails when some visit day, other than their
last, has no visit in the 30 days after it. `NOT EXISTS` such a day, together with
`COUNT(*) >= 2`, gives the same answer. `LEAD` works too, looking forward from each visit instead
of back.

## Common mistakes

- **Any gap instead of every gap.** `HAVING MIN(gap_days) <= 30`, or `WHERE gap_days <= 30`
  before grouping, keeps a patient with one short gap however long the others are: gaps of 5, 10
  and 45 pass.
- **The empty "for all".** "No gap over 30 days" is true of a patient with no gaps at all.
  `NOT IN` (or `NOT EXISTS`) against the patients with a long gap, or
  `COUNT(*) FILTER (WHERE gap_days > 30) = 0`, lets in every patient with a single visit. Each
  of those needs the `COUNT(*) >= 2` as well.
- **`< 30`.** 30 days or less includes exactly 30.
- **Timestamps instead of dates.** `scheduled_at - LAG(scheduled_at) <= INTERVAL '30 days'`
  measures hours: 08:00 on 1 March to 18:45 on 31 March is more than 30 days of hours, yet 30
  calendar days. Taking the day part of that interval goes wrong the other way, keeping 19:30 to
  07:15 thirty-one dates later.
- **A calendar month.** `prev_day + INTERVAL '1 month'` lets 15 January to 15 February (31 days)
  through and stops 31 January to 2 March (30 days). Thirty days is thirty days.
- **Ordering by `appointment_id`.** Ids don't follow time, so the "previous" visit can be a later
  one and the gaps are nonsense, sometimes negative.
- **No `PARTITION BY patient_id`.** The previous row is the last patient seen, usually someone
  else, so a long gap hides behind other people's visits.
- **Counting every booking.** A no-show halfway through a 50-day gap makes it look like two short
  ones, and a no-show long after the last visit makes a long gap that never happened.
- **`DISTINCT` visit days.** The gaps between days come out right, but two visits on one day
  become one, so `visits` is short and a patient whose two visits share a day drops out.
- **Measuring from the first visit.** "Within 30 days of the previous one" chains: visits 20 days
  apart qualify, however long the run.

## In an interview

Say out loud that this is a "for all" question, and turn it into an aggregate you can test:
"the longest gap is at most 30". Then ask what happens to someone with one visit. Logic says
"every gap of an empty set is short", so a `NOT EXISTS` query includes them; the business almost
never wants that, so add the count check and mention why it's there.
