## Approach

Each message has two users in two roles, and each role needs its own ban check, so join
`users` twice under two aliases:

```sql
JOIN users s ON s.user_id = m.sender_id
JOIN users r ON r.user_id = m.recipient_id
```

Then keep the week and the messages where neither side was banned at the time:

```sql
AND (s.banned_at IS NULL OR s.banned_at > m.sent_at)
AND (r.banned_at IS NULL OR r.banned_at > m.sent_at)
```

`banned_at > sent_at` (strictly later) means a message sent at the very moment of the ban is
out, as the statement asks. The `IS NULL` branch keeps users who were never banned: a comparison
with NULL is never true, so without it they would all disappear.

"Replied to" is a question about other rows of the same table: does any message name this one
in `reply_to_message_id`? `EXISTS` answers yes or no, so a message answered three times is
still one replied message. Bans and the week play no part here; a reply sent next month still
counts.

Group by `sent_at::date` and divide in `numeric`:
`ROUND(100.0 * COUNT(*) FILTER (WHERE replied) / COUNT(*), 1)`. A day with no counted messages
has no rows, so it never reaches the `GROUP BY`; that is the "leave it out" the statement asks
for. One `NOT EXISTS` against `users` with `user_id IN (m.sender_id, m.recipient_id)` is an
equally good ban check.

## Common mistakes

- **Checking only the sender.** Members keep messaging spam accounts after they are banned
  ("please stop"), and those messages are usually not answered. They drag the rate down.
- **One join for both roles.** `JOIN users u ON u.user_id IN (m.sender_id, m.recipient_id)`
  gives each message two rows, and the ban filter runs on each row separately. A message with
  one banned side survives through the other side's row, so it is still counted.
- **Banned at any time.** `banned_at IS NULL` throws out every message of an account banned
  later, including the normal conversations it had before the ban.
- **`NOT IN` to find unanswered messages.** `reply_to_message_id` is NULL for every message
  that isn't a reply, and `x NOT IN (…, NULL)` is never true, so nothing looks unanswered and
  every day shows `100.0`.
- **A plain `LEFT JOIN` to the replies.** A message with three replies joins three times and is
  counted three times. Use `EXISTS`, or join a `DISTINCT` list of answered ids.
- **Integer division.** `100 * replied / messages` is computed in integers, so 2 out of 3 is
  `66`, not `66.7`. Make one side numeric (`100.0`).
- **`BETWEEN '2025-05-05' AND '2025-05-11'`.** The upper end is midnight at the start of
  Sunday, so almost all of Sunday is lost. Use `>= '2025-05-05'` and `< '2025-05-12'`.

## In an interview

When a table appears in two roles, say so before writing the join, and give the aliases role
names (`s` for sender, `r` for recipient) rather than `u1` and `u2`. Then state the time rule for
the ban: "banned at send time" is a comparison between two columns from different tables, which
is easy to get right once said out loud and easy to miss as `banned_at IS NULL`.
