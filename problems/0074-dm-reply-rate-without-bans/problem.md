---
id: 74
slug: dm-reply-rate-without-bans
title: Direct-message reply rate, bans excluded
difficulty: medium
categories: [joins, self-joins, nulls, dates]
domain: social
ordered: true
hints:
  - Every message involves two users, and each needs its own ban check. Join users twice, once as the sender and once as the recipient, with a different alias for each role.
  - "A user is banned for a message when banned_at is on or before sent_at. A NULL banned_at means never banned, and a comparison with NULL is never true: say so with IS NULL. A message is replied to when some message names it in reply_to_message_id; test that with EXISTS, so several replies still count once."
  - "JOIN users s ON s.user_id = m.sender_id JOIN users r ON r.user_id = m.recipient_id WHERE (s.banned_at IS NULL OR s.banned_at > m.sent_at) AND (r.banned_at IS NULL OR r.banned_at > m.sent_at)"
added: 2026-12-10
---

Lumenreed lets members send each other direct messages. The messaging team wants a daily **reply
rate** for the week of **Monday 5 May to Sunday 11 May 2025**, but conversations with banned
accounts skew it (spammers send a lot and nobody answers), so those are kept out.

- `users` has one row per account. `banned_at` is when the account was banned, or NULL if it
  never was. Bans are never lifted. The trust and safety team often backdates a ban to when the
  abuse started, so an account can have messages sent after its `banned_at`.
- `direct_messages` has one row per message, from `sender_id` to `recipient_id` (never the same
  user). When a message is a reply, `reply_to_message_id` is the message it answers, otherwise it
  is NULL. Only the recipient of a message can reply to it, and they can reply more than once.
  A reply is a message too.

A user **is banned for a message** if their `banned_at` is at or before the message's
`sent_at`; a message sent at exactly `banned_at` counts as banned. A message **counts** when it
was sent in the week (from `2025-05-05 00:00:00` up to but not including `2025-05-12
00:00:00`) and **neither its sender nor its recipient** was banned for it.

A counted message **was replied to** when at least one message in `direct_messages` has it as
`reply_to_message_id`, whenever that reply was sent and whoever has been banned since.

A day's **reply rate** is the counted messages sent that day that were replied to, as a
percentage of the counted messages sent that day, **rounded to 1 decimal place** (1 out of 3 is
`33.3`). Round only the final percentage. All times are UTC.

**Output columns**, in this order:

| Column | Meaning |
|---|---|
| `sent_on` | the day, a `date` such as `2025-05-05` |
| `messages` | the number of counted messages sent that day (an integer) |
| `reply_rate_pct` | the day's reply rate, a percentage rounded to 1 decimal place |

Return one row per day of the week that has at least one counted message; leave out days with
none. Order the rows by `sent_on` ascending (`ORDER BY sent_on`).
