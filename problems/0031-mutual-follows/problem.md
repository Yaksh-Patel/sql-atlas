---
id: 31
slug: mutual-follows
title: Mutual follows
difficulty: medium
categories: [self-joins, dedup]
domain: social
ordered: true
hints:
  - Two users are mutual when a follow exists in each direction. Match each follow against `follows` again, with follower and followee swapped.
  - That match finds each pair twice, once from each side. Keep only the side where the follower has the lower id, which also drops self-follows. Repeated rows multiply the matches, so remove duplicates at the end.
  - "`JOIN follows f2 ON f2.follower_id = f1.followee_id AND f2.followee_id = f1.follower_id`, with `WHERE f1.follower_id < f1.followee_id` and `SELECT DISTINCT`."
added: 2026-12-06
---

Lumenreed wants to suggest group chats to people who already follow each other. Find every pair
of users who **follow each other**: user A follows user B, and user B follows user A.

`follows` has one row per follow, but it isn't clean:

- The same follow can appear more than once, with different `followed_at` times (an app retry
  logged it twice). Repeated rows are still one follow.
- An old client bug let a few users follow themselves. Following yourself doesn't make a mutual
  pair.

For example, if 4001 follows 4002 (logged twice) and 4002 follows 4001, that is one row:
`user_a` 4001, `user_b` 4002. If 4003 follows 4001 and 4001 never follows back, there is no row
for them.

| Column | Meaning |
|---|---|
| `user_a` | the lower user id of the pair |
| `user_b` | the higher user id of the pair |

One row per mutual pair. Order by `user_a`, then by `user_b`, both lowest first.
