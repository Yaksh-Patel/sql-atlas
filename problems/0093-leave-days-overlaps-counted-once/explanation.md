## Approach

This is **merging intervals**, with whole dates instead of times, and two twists: both end days
are included, and only part of the calendar is in scope.

1. **Clip to 2025 first.** Keep the absences that touch 2025 (`starts_on <= '2025-12-31' AND
   ends_on >= '2025-01-01'`) and cut each one to its 2025 part with
   `GREATEST(starts_on, DATE '2025-01-01')` and `LEAST(ends_on, DATE '2025-12-31')`. From here
   on nothing outside the year exists, so spells crossing a year end are measured by their 2025
   days automatically.
2. **Flag where spells start.** Sort each person's pieces by start (then `absence_id`, so equal
   starts have a fixed order). A piece starts a new spell when it begins more than one day after
   the latest end among all the earlier pieces:

```sql
CASE WHEN starts <= MAX(ends) OVER (PARTITION BY employee_id ORDER BY starts, absence_id
                       ROWS BETWEEN UNBOUNDED PRECEDING AND 1 PRECEDING) + 1
     THEN 0 ELSE 1 END AS new_spell
```

   The `+ 1` is what makes back-to-back leave one spell: dates are inclusive, so leave ending on
   the 18th and leave starting on the 19th leave no day free between them. The first piece has
   no earlier rows, the `MAX` is NULL, and it is flagged as a start.
3. A running `SUM(new_spell)` numbers the spells. Each spell runs from its earliest start to its
   latest end, so it has `MAX(ends) - MIN(starts) + 1` days, and overlapping days are counted
   once because they sit inside that one range.
4. Per employee, `SUM` the spell lengths, `COUNT` the spells and take the `MAX`.

The other natural shape is day by day: expand each piece into its dates with
`generate_series`, keep the `DISTINCT` (employee, day) pairs, and find runs of consecutive dates
with `day - ROW_NUMBER() OVER (PARTITION BY employee_id ORDER BY day)`. It is easier to get
right and fine for a year of leave; the interval version scales with the number of absences
rather than the number of days.

## Common mistakes

- **Adding up absence lengths.** Summing `ends_on - starts_on + 1` per absence counts a day
  twice when sick leave lands in the middle of a holiday, and a duplicate entry doubles it.
- **Merging only overlaps.** `starts <= MAX(ends) …` without the `+ 1` splits back-to-back
  absences into two spells, which with inclusive dates have no gap at all. (The same condition
  is right for half-open time intervals, which is why it is easy to carry over by mistake.)
- **Comparing with the previous piece only.** `LAG(ends)` looks at the last piece, but a long
  parental leave can outlast several short absences logged inside it. After the first of them
  ends, the next one seems to start after a gap and a spell is cut in the middle.
- **Forgetting the `+ 1` in the length.** `MAX(ends) - MIN(starts)` is the number of nights,
  not days: a one-day absence comes out as 0.
- **Clipping one end only, or choosing absences by start date.** Leave booked from
  22 December into January counts its January days unless the end is cut back, and leave that
  began in December 2024 and ran into January 2025 has 2025 days even though it didn't start
  in 2025.

## In an interview

Ask whether the dates are inclusive and whether touching periods should merge; the answers
change the merge condition by exactly one day. Then say you'd clip to the reporting window
before merging, so the window rule lives in one place. Mentioning that the day-expansion
version is simpler but grows with the length of the leave, while the window version grows only
with the number of rows, shows you know the trade-off.
