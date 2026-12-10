---
id: 54
slug: rank-within-guild
title: Rank players within their guild
difficulty: easy
categories: [window-functions, ranking]
domain: gaming
ordered: true
hints:
  - Each guild is its own small leaderboard. A window function can number rows within groups without collapsing them; which clause splits the rows into groups?
  - Tied members share a position and the next one skips (1, 2, 2, 4). Of ROW_NUMBER, RANK and DENSE_RANK, only one numbers like that.
  - "In Postgres a descending sort puts NULLs first, so say where they go: RANK() OVER (PARTITION BY guild_id ORDER BY season_xp DESC NULLS LAST)."
added: 2026-12-09
---

Gravelpine Games has added **guilds**: teams of players who earn season XP together. Each guild's
page will show its own leaderboard, so the team wants every member's position **within their
guild**.

`guild_members` has one row per player in a guild; a player belongs to at most one guild.
`season_xp` is the XP the member has earned this season. It is tallied once a night, so a member
who joined since the last tally has no XP yet: their `season_xp` is NULL. That is not the same as
`0`, which means the member was tallied and earned nothing.

A member's **guild position** works like a leaderboard, highest XP first:

- Members with equal XP share a position, and the next position skips past them: XP of 900,
  800, 800 and 700 gets positions 1, 2, 2 and 4.
- Members with no XP yet (NULL) go **below everyone with XP**, members on `0` included. All of a
  guild's members with no XP share one position: 1 plus the number of members with XP.
- Positions restart at 1 in every guild.

**Output columns**, in this order:

| Column | Meaning |
|---|---|
| `guild_id` | the guild |
| `player_id` | the member |
| `season_xp` | their season XP, as in the table (NULL stays NULL) |
| `guild_position` | their position within the guild (an integer) |

Return one row per row of `guild_members`, ordered by `guild_id`, then `guild_position`, then
`player_id`, all ascending (`ORDER BY guild_id, guild_position, player_id`).
