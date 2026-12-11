---
id: 92
slug: conversations-from-direct-messages
title: Conversations from direct messages
difficulty: medium
categories: [window-functions, lag-lead, gaps-islands, dates]
domain: social
ordered: true
hints:
  - A conversation belongs to two members, whoever is writing. Give every message an unordered pair, the smaller id and the larger id, so a message from A to B and one from B to A land in the same pair.
  - Within each pair, in time order, look back at the message just before each one. The pair's first message, or a gap of 60 minutes or more, starts a conversation; a running total of those starts numbers the conversations, ready to group by.
  - "LEAST(sender_id, recipient_id) AS user_a, GREATEST(sender_id, recipient_id) AS user_b, then CASE WHEN prev_sent_at IS NULL OR sent_at - prev_sent_at >= INTERVAL '60 minutes' THEN 1 ELSE 0 END"
added: 2026-12-10
---

Lumenreed doesn't group direct messages into conversations, so the messaging team wants them
rebuilt: a back-and-forth between two members is one conversation until it goes quiet for an
hour.

Each row of `direct_messages` is one message from `sender_id` to `recipient_id`.

A conversation belongs to a **pair** of members, whichever of them is writing: a message from 4002
to 4001 and one from 4001 to 4002 are in the same pair, with the smaller id as `user_a`. Take each
pair's messages, in both directions, in time order. The first starts a conversation. Each later
message joins the conversation of the pair's previous message if it was sent less than 60 minutes
after it, and starts a new conversation after a gap of 60 minutes or more. Only gaps within the
same pair count: what either member sends to other people in between is ignored.

For example, a pair's messages at 08:00:00, 08:20:30 and 09:20:29 are one conversation (the last
gap is 59 minutes 59 seconds), and a fourth at 10:20:29, exactly 60 minutes later, starts a new
one.

List every conversation.

| Column | Meaning |
|---|---|
| `user_a` | the smaller of the pair's two member ids |
| `user_b` | the larger of the pair's two member ids |
| `started_at` | when its first message was sent, as a timestamp |
| `ended_at` | when its last message was sent (the same as `started_at` for a single message) |
| `messages` | the number of messages in it, from both members |

One row per conversation. Order by `user_a`, then `user_b`, then `started_at`, earliest first.
