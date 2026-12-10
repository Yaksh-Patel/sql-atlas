## Approach

Two ideas, one after the other.

**An unordered pair.** A conversation doesn't care who is writing, so every message gets the same
key whichever way it goes: the smaller id first.

```sql
LEAST(sender_id, recipient_id) AS user_a, GREATEST(sender_id, recipient_id) AS user_b
```

**Sessions within the pair.** Put each pair's messages in time order and look back one message
with `LAG(sent_at) OVER (PARTITION BY user_a, user_b ORDER BY sent_at, message_id)`. A message
starts a conversation when there is no previous message, or the quiet before it was an hour or
more:

```sql
CASE WHEN prev_sent_at IS NULL OR sent_at - prev_sent_at >= INTERVAL '60 minutes' THEN 1 ELSE 0 END
```

A running `SUM` of that flag, over the same partition and order, gives every message the number
of its conversation (1, 1, 1, 2, 2, 3, …). Group by pair and that number: `MIN(sent_at)` and
`MAX(sent_at)` are the start and end, `COUNT(*)` the messages.

`>=` is the statement's boundary: exactly `01:00:00` of quiet starts a new conversation.
Subtracting two timestamps gives an `interval`, and comparing it with another interval is exact,
whatever the number of days in it. Two messages at the same second have a gap of 0, so they are
always together; `message_id` in the `ORDER BY` only makes the order of the tied rows fixed.

The same flags can be carried forward instead of summed: a running `MAX` of the start times
(`MAX(CASE WHEN … THEN sent_at END) OVER (…)`) gives each message its conversation's
`started_at` directly, ready to group by.

## Common mistakes

- **Partitioning by sender and recipient as they are.** That splits a pair into two one-way
  threads. When two people take turns every 40 minutes, each of them writes only every 80, so
  each thread looks like a string of separate conversations. The quiet has to be measured across
  both directions.
- **`>` instead of `>=`.** A gap of exactly 60 minutes then stays in the same conversation. The
  statement says it starts a new one, and so does "60 minutes or more of quiet".
- **`LAG` without `PARTITION BY`.** The previous message is then whatever anyone sent last. A
  member chatting to someone else in the meantime fills the quiet hour, and two conversations
  merge.
- **`EXTRACT(HOUR FROM gap) >= 1`.** `EXTRACT` reads one field of the interval, not its length.
  `2 days 00:15:00` has 0 in the hours field, so a two-day silence doesn't split. Compare
  intervals directly, or use `EXTRACT(EPOCH FROM gap)` (seconds) if you want a number.
- **Grouping by clock hour.** `date_trunc('hour', sent_at)` is not a session: a chat from 10:50
  to 11:20 is one conversation but two clock hours.

## In an interview

Say the two keys out loud before writing: "the pair is unordered, so LEAST and GREATEST; the
session boundary is a gap of at least 60 minutes within the pair". Then ask about the boundary
(is exactly 60 minutes a new conversation?) and about ties; both change answers. If asked how
this scales, mention that the whole thing is one sort per pair and no self-join, which is why
the window-function version is the standard one.
