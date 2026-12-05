## Approach

Give each user a cohort week, then decide once per user whether they came back in week 1, then
count per cohort.

`date_trunc('week', signed_up_at)` returns the Monday 00:00 that starts the ISO week, as a
timestamp; casting it to `date` gives the output type the statement asks for. Because week 1 is
the same seven days for the whole cohort, it is a fixed offset from that Monday, and adding an
integer to a `date` adds days:

```sql
WHERE e.occurred_at >= c.cohort_week + 7
  AND e.occurred_at <  c.cohort_week + 14
```

`SELECT DISTINCT c.user_id` over those matches gives one row per retained user, however many
events they had. Finally the cohorts are the left side of a `LEFT JOIN` to that list, so every
cohort keeps its row: `COUNT(*)` is the cohort size and `COUNT(r.user_id)` counts only the users
who matched, giving 0 for a cohort where no one came back.

## Common mistakes

- **Counting activity in the signup week.** A window like "after signing up and before the end
  of week 1" counts a user who was busy on day one and never returned. Week 1 starts at
  `cohort_week + 7`.
- **Days 7 to 13 after each user's own signup.** That is a different metric (user-relative
  retention). Here a user who joined on Sunday night and came back on Monday is retained, and one
  who joined on a Friday and came back ten days later, in week 2, is not.
- **Week numbers plus one.** `EXTRACT(week …) = EXTRACT(week …) + 1` fails at the end of the year:
  the week after ISO week 52 is week 1 of the next year. Compare dates instead.
- **An inner join between cohort sizes and retained counts.** A cohort where no one came back has
  no row on the retained side, so it vanishes from the result instead of showing 0.
- **Counting events.** `COUNT(e.event_id)` after joining events counts each event in week 1, so a
  keen user counts six times and retention can pass 100%.
- **Integer division.** `100 * COUNT(r.user_id) / COUNT(*)` divides two integers: 1 out of 3
  becomes `33`, not `33.3`.

## In an interview

Say which definition of "week 1" you are using: the calendar week after the signup week (as
here, so a cohort is compared on the same seven days) or days 7 to 13 after each user's signup.
Both are common, and they give different numbers for anyone who signs up late in the week. Also
mention that the most recent cohorts' week 1 may not have finished yet, so their retention looks
low; dashboards usually hide incomplete cohorts.
