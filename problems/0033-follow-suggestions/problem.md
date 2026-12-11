---
id: 33
slug: follow-suggestions
title: Accounts to follow, from the people you follow
difficulty: hard
categories: [self-joins, anti-joins, ranking, ctes]
domain: social
ordered: true
hints:
  - Clean the follows first (one row per follower and followee, no self-follows), then match that set against itself to go two steps out. The middle person must be someone the user follows.
  - Remove the user themself and the accounts they already follow before counting, and so before the top-three cut. Count distinct middle people and keep counts of 2 or more.
  - "`ROW_NUMBER() OVER (PARTITION BY user_id ORDER BY followed_by_count DESC, suggested_id)`, keeping numbers 1 to 3."
added: 2026-12-06
---

Lumenreed is adding a "suggested for you" panel. For each user it shows up to three accounts they
don't follow yet, chosen because several of the people they follow already follow those
accounts.

`follows` has one row per follow, but it isn't clean:

- The same follow can appear more than once, with different `followed_at` times (an app retry
  logged it twice). Repeated rows are still one follow.
- An old client bug let a few users follow themselves. Those rows are not follows.

Account C is a **suggestion** for user U when C is not U, U doesn't already follow C, and at
least two different people that U follows each follow C. Its **followed-by count** is the number
of distinct people U follows who follow C. Direction matters: someone who follows U, but whom U
doesn't follow, adds nothing.

For example, U follows A, B and E. A and B both follow D, and only E follows F: D is a
suggestion with a count of 2, and F is not one. If A and B both follow U back, U is still not
their own suggestion.

Each user keeps at most three suggestions: the highest count first, and the lower
`suggested_id` first between equal counts. They are numbered 1, 2, 3 in that order, with no
shared numbers.

List every user's kept suggestions.

| Column | Meaning |
|---|---|
| `user_id` | the user who gets the suggestion |
| `suggested_id` | the suggested account |
| `followed_by_count` | its followed-by count for this user (2 or more) |
| `suggestion_rank` | 1, 2 or 3: its place in the user's list |

One row per kept suggestion; users with none don't appear. Order by `user_id`, then by
`suggestion_rank`.
