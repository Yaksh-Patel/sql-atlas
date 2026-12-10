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
  - Within each pair, in time order, compare each message with the one before it (`LAG`). The pair's first message, or a gap of 60 minutes or more, starts a conversation; a running `SUM` of those starts numbers the conversations.
  - "LEAST(sender_id, recipient_id) AS user_a, GREATEST(sender_id, recipient_id) AS user_b, then CASE WHEN prev_sent_at IS NULL OR sent_at - prev_sent_at >= INTERVAL '60 minutes' THEN 1 ELSE 0 END"
added: 2026-12-10
---

Lumenreed doesn't group direct messages into conversations, so the messaging team wants them
rebuilt from the messages: a back-and-forth between two members is one conversation until it
goes quiet for an hour.

`direct_messages` has one row per message, from `sender_id` to `recipient_id` (never the same
member), sent at `sent_at` (UTC).

**Pairs.** A conversation is between two members, whichever of them is writing: a message from
4002 to 4001 and one from 4001 to 4002 belong to the same pair, written with the smaller id as
`user_a` and the larger as `user_b`.

**Conversations.** Take each pair's messages, in both directions, in time order.

- The pair's first message starts a conversation.
- Each later message joins the conversation of the pair's previous message if it was sent
  **less than 60 minutes** after it, whoever sent either message. A gap of **60 minutes or
  more** starts a new conversation: exactly 60 minutes (`01:00:00`) starts a new one, 59 minutes
  59 seconds does not.
- Gaps are measured only between messages of the **same pair**. The same member chatting with
  someone else in the meantime doesn't matter.
- Two messages of a pair sent at the same moment are in the same conversation. A conversation
  can run past midnight, and it can have messages from only one of the two members.

**Output columns**, in this order:

| Column | Meaning |
|---|---|
| `user_a` | the smaller of the pair's two member ids |
| `user_b` | the larger of the pair's two member ids |
| `started_at` | the `sent_at` of the conversation's first message, a `timestamp` |
| `ended_at` | the `sent_at` of its last message, a `timestamp` (the same as `started_at` for a one-message conversation) |
| `messages` | the number of messages in the conversation, from both members (an integer) |

Return one row per conversation. Order the rows by pair, then time
(`ORDER BY user_a, user_b, started_at`).
