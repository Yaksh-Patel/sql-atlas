## Approach

Work at the grain of one row per cohort user, then count. Start from the March signups (a
half-open range, `>= '2024-03-01' AND < '2024-04-01'`) and `LEFT JOIN` their events, so users who
never did anything stay in. Grouping by user, two conditional aggregates boil each user's events
down to the two moments the funnel needs:

```sql
MIN(CASE WHEN e.event_type = 'note_create' THEN e.occurred_at END) AS first_create,
MAX(CASE WHEN e.event_type = 'note_share'  THEN e.occurred_at END) AS last_share
```

A user has *some* share after their first note exactly when their *latest* share is after it, so
step 3 is `last_share > first_create`. If either time is NULL the comparison is NULL, and
`COUNT(CASE WHEN … THEN 1 END)` doesn't count it. Step 2 is simply `COUNT(first_create)`.

Each rate divides by the step before it, with `100.0` to force numeric division and `NULLIF` to
turn a zero denominator into NULL:

```sql
ROUND(100.0 * shared_note / NULLIF(created_note, 0), 1) AS share_rate_pct
```

## Common mistakes

- **Counting events.** `SUM(CASE WHEN event_type = 'note_create' THEN 1 ELSE 0 END)` over the
  joined events counts notes, so a prolific writer counts five times and the rates can pass 100%.
- **Ignoring the order of steps.** "Created a note and shared a note" counts a user who only
  shared a team note before ever writing one. The share has to come after the first note.
- **Comparing the first share with the first note.** A user who shared a team note on day one,
  then wrote a note and shared again, did reach step 3. Their first share is too early, but their
  latest is not.
- **Dividing step 3 by signups.** That is the overall signup-to-share rate. The statement asks
  for step-to-step conversion, so the denominator is the users at step 2.
- **Integer division.** `100 * created_note / signed_up` divides two integers and drops the
  fraction: 5 out of 7 becomes `71`, not `71.4`.
- **`BETWEEN '2024-03-01' AND '2024-03-31'` on the timestamp.** The upper end is midnight at the
  start of 31 March, so anyone who signed up later that day falls out of the cohort.

## In an interview

Ask whether a funnel should be "ordered" (each step after the previous one) or just "did each
thing at some point", and whether there is a time limit (shared within 7 days of signing up).
Both change the numbers a lot, and product teams often mean the strict version without saying so.
