## Approach

Peak concurrency is a **running total over an event stream**. Each play becomes two events, +1
at its start and −1 at its end. Sorted by time, the running sum of those events is the number of
plays running just after each event, and the account's peak is the largest value it reaches.

1. Keep the plays with a positive duration (`WHERE seconds_watched > 0`) and work out each end
   time: `started_at + seconds_watched * interval '1 second'`.
2. `UNION ALL` a +1 row per start and a −1 row per end.
3. Take the running sum per account. The ordering is the whole problem:

```sql
SUM(delta) OVER (PARTITION BY viewer_id ORDER BY at, delta ROWS UNBOUNDED PRECEDING) AS streams
```

   Sorting by `delta` after `at` puts the −1s before the +1s at the same second, which is exactly
   the half-open rule: a play ending at 21:00:00 has stopped before the one starting at 21:00:00
   is counted.
4. Per account, keep the largest `streams` and the earliest `at` with that value (`DISTINCT ON
   (viewer_id) … ORDER BY viewer_id, streams DESC, at`), then join the plan and keep the accounts
   whose peak is greater than the limit.

Within one instant the partial sums only dip (while the ends are applied) and then climb to the
true count (as the starts are applied), so the largest value at that instant is always the true
count, and plays starting at the same second need no further tie-breaker.

Two other correct shapes:

- **Net change per instant.** Group the events by account and time first (`SUM(delta) … GROUP BY
  viewer_id, at`), then run the total over the instants. Ends and starts at the same second cancel
  inside the group, so no tie-break is needed. A window with `ORDER BY at` and the default `RANGE`
  frame does the same thing implicitly: rows with equal `at` are peers and all see the sum through
  the end of that instant.
- **Self-join at each start.** The count can only go up when a play starts, so the peak is reached
  at some start. For every start, count the plays with `o.started_at <= s.started_at AND
  o.ended_at > s.started_at`. This is quadratic per account, which is fine at this size.

## Common mistakes

- **Starts before ends at the same instant** (`ORDER BY at, delta DESC`). Back-to-back plays, or
  a new play started the second another finished, are counted as overlapping, and so is a 0-second
  play's own start and end.
- **Counting overlapping pairs.** "How many plays overlap this one at any point" is not
  concurrency: a long film overlapped by a short play early on and another later gives three,
  though only two were ever running together.
- **Forgetting the −1 events.** Without them the running total just counts every play the account
  has started so far.
- **Keeping plays with a NULL duration.** Their end time is NULL, the −1 row sorts after every real
  time, and the +1 is never taken back, so the count stays one too high from that play onwards.
- **Counting plays per clock hour.** Plays at 20:50, 20:55 and 21:05 can all be running at 21:05
  while no hour has more than two starts; two short plays in the same hour may never overlap.
- **Strict `<` in the self-join** (plays that started earlier, plus the play itself). Plays
  started at the same second never count each other, so a household that presses play together
  looks like one screen.

## In an interview

Say how you treat the boundary before writing anything: closed or half-open intervals change the
answer, and the event sort order is how you encode the choice. It is also worth mentioning that
the event stream is linear after the sort, while the self-join is quadratic in plays per account,
and that `viewers.plan` is the current plan: an account that upgraded mid-period would need a plan
history to be judged fairly.
