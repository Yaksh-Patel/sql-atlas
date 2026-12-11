---
id: 54
slug: rank-within-guild
title: Rank players within their guild
difficulty: easy
categories: [window-functions, ranking]
domain: gaming
ordered: true
hints:
  - Each guild is its own small leaderboard. A window function can number rows within groups without collapsing them; which part of it splits the rows into groups?
  - Tied members share a position and the next one skips (1, 2, 2, 4). Of the three numbering window functions, only one numbers like that. Postgres puts NULLs first in a descending sort unless you say otherwise.
  - "`RANK() OVER (PARTITION BY guild_id ORDER BY season_xp DESC NULLS LAST)`"
added: 2026-12-09
---

Gravelpine Games has added **guilds**, teams of players who earn season XP together, and each
guild's page will show its own leaderboard: every member's position within their guild.

`guild_members` has one row per member. `season_xp` is tallied once a night, so a member who
joined since the last tally has a blank (NULL) `season_xp`. That is not the same as `0`, which
means the member was tallied and earned nothing.

A member's **guild position** is 1 plus the number of guildmates ranked above them: everyone with
more XP, or, for a member with no XP yet, everyone who has XP (0 included). So tied members share
a position and the next one skips, members with no XP share the last position, and positions
restart at 1 in every guild. For example, a guild with XP of 4200, 3100, 3100, 2500 and blank
gets positions 1, 2, 2, 4 and 5.

| Column | Meaning |
|---|---|
| `guild_id` | the guild |
| `player_id` | the member |
| `season_xp` | their season XP as stored (blank stays blank) |
| `guild_position` | their position within the guild |

One row per member. Order by `guild_id`, then `guild_position`, then `player_id`, all lowest
first.
