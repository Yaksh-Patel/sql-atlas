---
id: 60
slug: pc-and-console-not-mobile
title: Played on PC and console but never on mobile
difficulty: medium
categories: [set-ops, nulls]
domain: gaming
ordered: false
hints:
  - Build three lists of player ids from the season's sessions, one per platform. The answer is the PC list, kept only where it is also in the console list, minus the mobile list.
  - INTERSECT binds more tightly than UNION and EXCEPT, so `a EXCEPT b INTERSECT c` means `a EXCEPT (b INTERSECT c)`. Write the brackets you mean. And guest sessions have no player_id, which is a NULL in the mobile list.
  - "(pc INTERSECT console) EXCEPT mobile, where each is SELECT player_id FROM sessions WHERE platform = … AND started_at >= '2025-07-01' AND started_at < '2025-10-01'. Then join players for the handle."
added: 2026-12-09
---

Gravelpine Games is launching the arena on phones and wants to invite a test group: players who
played on **both PC and console** during season **2503**, but **never on mobile** in that season.

Each row of `sessions` is one time the game was opened, on one `platform`: `pc`, `console` or
`mobile` (always one of these three, in lower case).

- Season 2503 runs from `2025-07-01 00:00` (inclusive) to `2025-10-01 00:00` (exclusive). A
  session belongs to the season in which it **started**, even if it ended after the season
  closed. Sessions in other seasons don't count either way: a player who was on mobile last
  season but not in 2503 can still be invited.
- A player qualifies with at least one PC session and at least one console session in the
  season, and no mobile session in the season.
- Guest sessions, played without signing in, have a NULL `player_id`. They belong to no player:
  ignore them.

**Output columns**, in this order:

| Column | Meaning |
|---|---|
| `player_id` | a qualifying player |
| `handle` | their handle, from `players` |

Return one row per qualifying player, with no duplicates. Row order doesn't matter.
