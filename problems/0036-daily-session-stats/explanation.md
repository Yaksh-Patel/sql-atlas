## Approach

This is **sessionisation**: cut each user's event stream wherever there is a long enough quiet
spell, then treat each piece as one row.

1. For every event, find the gap since the same user's previous event with `LAG`, partitioned by
   user and ordered by time (`event_id` breaks ties between events at the same instant).
2. Flag the events that start a session: the user's first event, whose `LAG` is NULL, and any
   event more than 30 minutes after the previous one. A running `SUM` of the flags numbers each
   user's sessions 1, 2, 3, …:

```sql
SUM(CASE WHEN gap IS NULL OR gap > INTERVAL '30 minutes' THEN 1 ELSE 0 END)
    OVER (PARTITION BY user_id ORDER BY occurred_at, event_id) AS session_no
```

3. Group by `user_id, session_no` to get one row per session: its start (`MIN(occurred_at)`), its
   length in minutes (`EXTRACT(EPOCH FROM MAX(occurred_at) - MIN(occurred_at)) / 60`) and its
   event count.
4. Group the sessions by `started_at::date`. Count them, take
   `PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY minutes)` cast to `numeric` before `ROUND`, and
   compute the single-event share with `COUNT(*) FILTER (WHERE events = 1)`.

Because the date comes from the session's first event, after the sessions are built, a session
from 23:50 to 00:15 lands on the first date in one piece. `EXTRACT(EPOCH …)` gives the whole
length in seconds; `EXTRACT(MINUTE …)` would give only the minutes field, so a 125-minute session
would come out as 5. Test the single-event case with the event count, not with a zero length: two
events at the same instant are a session of length 0 with two events.

The alternatives build the same sessions in other ways: one numbers sessions across all users
with a single running `SUM` (which works only because every user's first event is flagged), the
other carries each session's start time forward with a running `MAX` and uses it as the key.

## Common mistakes

- **`LAG` without `PARTITION BY user_id`.** The gap is then measured to whoever acted last. Two
  users each opening the app 50 minutes apart, 25 minutes out of step, look like one unbroken
  stream, so four single-event sessions become two 50-minute ones.
- **`>=` instead of `>`.** The statement keeps a gap of exactly 30 minutes in the session.
  With `>=`, a user acting every 30 minutes for an hour and a half gets four single-event
  sessions instead of one 90-minute session.
- **Not flagging the first event.** `CASE WHEN gap > INTERVAL '30 minutes' THEN 1 ELSE 0 END`
  gives 0 for a NULL gap. Per user that only shifts the numbering, but with one global running
  `SUM` grouped by the session number alone, each user's first session is merged into the
  previous user's last one.
- **`AVG` instead of the median.** One three-hour session pulls the average far above what a
  typical session looks like; the median of 2, 4, 6 and 180 minutes is 5.
- **Partitioning by user and date.** It cuts every session at midnight: the half after midnight
  becomes a separate session on the next date, and both halves are shorter.
- **Statistics over event rows.** Tagging each event with its session's length and then taking
  the median over events counts a ten-event session ten times. The median and the share must be
  over sessions, one row each.

## In an interview

Say what the boundary is before writing the flag: "more than 30 minutes" versus "30 minutes or
more" is a product decision, and it changes the counts. It is also worth mentioning that the
30-minute threshold is a convention, not a law: teams often check the distribution of gaps
between events first and pick a cut-off where it drops away. And ask whether sessions should
be split by platform; here they are not, so a user moving from web to mobile stays in one session.
