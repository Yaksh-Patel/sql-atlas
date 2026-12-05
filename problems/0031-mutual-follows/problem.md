---
id: 31
slug: mutual-follows
title: Mutual follows
difficulty: medium
categories: [self-joins, dedup]
domain: social
ordered: true
hints:
  - Two users are mutual when a follow row exists in each direction. Join follows to itself with the follower and followee swapped.
  - The join finds each mutual pair twice, once from each side. Keep only the side where the follower has the lower id; that also drops self-follows.
  - Join on both columns swapped, ON f2.follower_id = f1.followee_id AND f2.followee_id = f1.follower_id, then use SELECT DISTINCT, because repeated follow rows multiply the matches.
added: 2026-12-06
---

Lumenreed wants to suggest group chats to people who already follow each other. Find every pair
of users who **follow each other**: user A follows user B, and user B follows user A.

The `follows` table has one row per follow, but it isn't clean:

- The same follow can appear more than once (an app retry logged it twice, with different
  `followed_at` times). Repeated rows are still one follow.
- An old client bug let a few users follow themselves (`follower_id = followee_id`). Ignore
  those rows: following yourself doesn't make a mutual pair.

**Output columns**, in this order:

| Column | Meaning |
|---|---|
| `user_a` | the lower `user_id` of the pair |
| `user_b` | the higher `user_id` of the pair |

Return each mutual pair exactly once, with the lower id in `user_a`. Order the rows by `user_a`
ascending, then `user_b` ascending (`ORDER BY user_a, user_b`).
