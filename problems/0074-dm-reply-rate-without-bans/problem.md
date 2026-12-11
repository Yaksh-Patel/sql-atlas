---
id: 74
slug: dm-reply-rate-without-bans
title: Direct-message reply rate, bans excluded
difficulty: medium
categories: [joins, self-joins, nulls, dates]
domain: social
ordered: true
hints:
  - "Every message involves two users, and each needs its own ban check. Join `users` twice, once as the sender and once as the recipient, with a different alias for each role."
  - "A user is banned for a message when `banned_at` is on or before `sent_at`. A blank `banned_at` means never banned, and a comparison with NULL is never true, so name that case. 'Was replied to' is a yes-or-no question about other rows of the same table: ask whether any reply exists, so several replies still count once. Dividing two whole-number counts drops the fraction."
  - "JOIN users s ON s.user_id = m.sender_id JOIN users r ON r.user_id = m.recipient_id WHERE (s.banned_at IS NULL OR s.banned_at > m.sent_at) AND (r.banned_at IS NULL OR r.banned_at > m.sent_at)"
added: 2026-12-10
---

Lumenreed's messaging team wants a daily reply rate for direct messages in the week of Monday
5 May to Sunday 11 May 2025. Conversations with banned accounts skew it (spammers send a lot and
nobody answers), so those are kept out.

`banned_at` is when an account was banned, blank (NULL) if never. Bans are never lifted and are
often backdated, so an account can have messages sent after its `banned_at`. A reply names the
message it answers in `reply_to_message_id`. All times are UTC.

A user is **banned for a message** if their `banned_at` is at or before the message's `sent_at`.
A message **counts** when it was sent from 00:00 on 5 May 2025 up to, but not including, 00:00 on
12 May 2025, and neither its sender nor its recipient was banned for it. A counted message **was
replied to** when at least one message names it in `reply_to_message_id`, whenever that reply
was sent and whoever has been banned since.

A day's **reply rate** is its counted messages that were replied to, as a percentage of its
counted messages. For example, if a day's counted messages are one question and two replies to
it (which got no replies themselves), the day has 3 messages and a rate of 33.3. A message sent
that day to an account banned an hour earlier doesn't count.

| Column | Meaning |
|---|---|
| `sent_on` | the day, as a date |
| `messages` | how many counted messages were sent that day |
| `reply_rate_pct` | that day's reply rate, rounded to 1 decimal place |

One row per day with at least one counted message. Order by `sent_on`, earliest first.
