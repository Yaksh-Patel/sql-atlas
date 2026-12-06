## Approach

This is **interval merging**, a gaps-and-islands problem where the islands are stretches of
time rather than runs of dates.

1. Drop cancelled appointments and give each slot an end:
   `scheduled_at + duration_min * INTERVAL '1 minute'`.
2. Within each provider-day, sort the slots by start (then `appointment_id`, so ties have a
   fixed order). A slot **starts a new block** when nothing earlier that day is still running
   at its start, that is, when it starts after the latest end among all the earlier slots:

   ```sql
   CASE WHEN starts_at <= MAX(ends_at) OVER (PARTITION BY provider_id, starts_at::date
            ORDER BY starts_at, appointment_id
            ROWS BETWEEN UNBOUNDED PRECEDING AND 1 PRECEDING)
        THEN 0 ELSE 1 END AS new_block
   ```

   The frame stops one row before the current slot. The first slot of a day has no earlier
   rows, the `MAX` is NULL, the comparison is not true, and it is flagged as a start. `<=`
   rather than `<` is what merges back-to-back slots: a slot starting at 09:30 when the latest
   end so far is 09:30 continues the block.
3. A running `SUM(new_block)` over the same order numbers the blocks.
4. Each block runs from its earliest start to its latest end. Group by provider, day and block
   number to get each block's length, then by provider and day to count blocks, add up their
   lengths and take the longest.

Measuring each block from `MIN(starts_at)` to `MAX(ends_at)` is what counts overlapping time
once: two 45-minute double bookings at 15:00 make one 45-minute block, not 90 minutes.

Other correct routes: take a running `MAX(ends_at)` that includes the current row and `LAG` it
by one; a **sweep line** that turns each slot into a +1 at its start and a −1 at its end and
starts a block whenever the running count rises from 0 (sort starts before ends at the same
instant, or touching slots split). Finding block starts and ends with `NOT EXISTS` and no window
functions is also correct, but it compares every slot with every other one, so on a full diary it
is far too slow to finish within the time limit here.

## Common mistakes

- **Comparing with the previous slot's end only.** `LAG(ends_at)` sees just the row before. A
  09:00–12:00 session with a 09:15–09:30 slot inside it: at 10:00 `LAG` says the last slot
  ended at 09:30 and opens a new block, although the long session is still running. You need
  the latest end over *all* earlier slots.
- **Adding up appointment lengths.** `SUM(duration_min)` counts every overlapping minute once
  per appointment, so double bookings and nested slots inflate the total and the longest block.
- **Splitting back-to-back slots.** `starts_at < MAX(…)` treats a slot starting exactly when the
  last one ends as a new block. With half-open intervals there is no free minute between them,
  and the statement says they are one block.
- **Keeping cancelled appointments.** A cancelled slot can bridge two blocks into one or stretch
  a block, and a day of nothing but cancellations then shows up as busy.
- **Partitioning by day only.** Without `provider_id` in the `PARTITION BY`, one clinician's
  appointment keeps another's block open, and blocks mix clinicians.
- **The default window frame.** With `ORDER BY` and no frame, `MAX(ends_at) OVER (…)` includes
  the current row, whose own end is always after its start, so no slot after the first ever
  starts a block and every day collapses into one span from first start to last end.

## In an interview

Ask whether touching intervals merge before you write anything: it is a one-character
difference (`<` against `<=`) that changes the block count but not the busy minutes. Then say
why `LAG` is not enough and the running maximum is: the counter-example is one long interval
with several short ones inside it, and drawing it on a timeline makes the point in seconds.
