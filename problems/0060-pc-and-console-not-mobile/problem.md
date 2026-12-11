---
id: 60
slug: pc-and-console-not-mobile
title: Played on PC and console but never on mobile
difficulty: medium
categories: [set-ops, nulls]
domain: gaming
ordered: false
hints:
  - "Build three lists of player ids from the season's sessions, one per platform. The answer is the PC list, kept only where it is also in the console list, minus the mobile list."
  - "When you combine lists with set operators, 'in both' binds more tightly than 'minus', so write the brackets you mean. Guest sessions put a NULL in the mobile list, and 'is not in a list that holds a NULL' is never true."
  - "(pc INTERSECT console) EXCEPT mobile, where each is SELECT player_id FROM sessions WHERE platform = … and started_at is in the season. Then join players for the handle."
added: 2026-12-09
---

Gravelpine Games is launching the arena on phones and wants to invite a test group: players who
played on both PC and console during season 2503, but never on mobile in that season.

Each row of `sessions` is one time the game was opened, on one `platform`: `pc`, `console` or
`mobile`. Guest sessions, played without signing in, have no `player_id` and belong to no player.

Season 2503 runs from 00:00 on 1 July 2025 up to, but not including, 00:00 on 1 October 2025. A
session belongs to the season it **started** in, even if it ended later. A player qualifies with
at least one PC session and at least one console session in the season, and no mobile session
in it. Sessions in other seasons don't count either way.

For example, a player with a PC session on 30 September at 23:00, a console session in August,
and a mobile session last June qualifies. Add one mobile session in July and they don't.

| Column | Meaning |
|---|---|
| `player_id` | a qualifying player |
| `handle` | their handle, from `players` |

One row per qualifying player, each once. Row order doesn't matter.
