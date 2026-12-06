---
id: 33
slug: follow-suggestions
title: Accounts to follow, from the people you follow
difficulty: hard
categories: [self-joins, anti-joins, ranking, ctes]
domain: social
ordered: true
hints:
  - Clean the follows first (one row per follower and followee, no self-follows), then join that set to itself to go two steps out. The middle person must be someone the user follows.
  - Before counting, drop candidates who are the user themself or whom the user already follows (NOT EXISTS). Count distinct middle people, and keep counts of at least 2.
  - Only then number each user's candidates with ROW_NUMBER() OVER (PARTITION BY user_id ORDER BY followed_by_count DESC, suggested_id) and keep numbers 1 to 3.
added: 2026-12-06
---

Lumenreed is adding a "suggested for you" panel. For each user it should show up to three
accounts they don't follow yet, chosen because several of the people they already follow
follow those accounts.

The `follows` table has one row per follow, but it isn't clean:

- The same follow can appear more than once (an app retry logged it twice, with different
  `followed_at` times). Repeated rows are still one follow.
- An old client bug let a few users follow themselves (`follower_id = followee_id`). Those rows
  are not follows: nobody counts as following themselves.

Account C is a **suggestion** for user U when all of these hold:

- C is not U, and U does not already follow C;
- at least **two different people that U follows** each follow C.

A suggestion's `followed_by_count` is the number of **distinct** people that U follows who
follow C. Follow direction matters: people who follow U, but whom U doesn't follow, are not
counted.

For each user, keep at most **three** suggestions: the highest `followed_by_count` first, and
between equal counts, the **lower** `suggested_id` first. Number the kept suggestions 1, 2, 3 in
that order (no shared numbers, no gaps). Users with no suggestion don't appear.

**Output columns**, in this order:

| Column | Meaning |
|---|---|
| `user_id` | the user who gets the suggestion |
| `suggested_id` | the suggested account |
| `followed_by_count` | how many distinct people that the user follows follow this account (an integer, at least 2) |
| `suggestion_rank` | 1, 2 or 3: the suggestion's place in the user's list |

Order the rows by `user_id`, then `suggestion_rank` (`ORDER BY user_id, suggestion_rank`).
