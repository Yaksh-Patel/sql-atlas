---
id: 43
slug: every-map-in-rotation
title: Players who have played every map in rotation
difficulty: medium
categories: [having, aggregation, subqueries]
domain: gaming
ordered: false
hints:
  - Keep only the matches on maps that are in rotation, then treat each player's matches as one group. What must be true of that group for the player to qualify?
  - A player qualifies when the number of different rotation maps they have played equals the number of maps in rotation. Take that number from the maps table rather than reading it off the data, and count maps, not matches.
  - HAVING COUNT(DISTINCT m.map_id) = (SELECT COUNT(*) FROM maps WHERE in_rotation)
added: 2026-12-06
---

Gravelpine Games is giving a "Cartographer" banner to every player who has played at least one
arena match on **every map in the current rotation**.

`maps` lists every arena map the game has ever had. The maps with `in_rotation = true` make up
the current rotation; there is always at least one. Retired maps (`in_rotation = false`) can no
longer be queued, but old matches on them are still in `matches`. Some matches have no map at
all (`map_id` is NULL): custom lobbies on levels built by players.

A player has **played** a map if they appear in `match_players` for a match on that map,
whatever the match's `mode` and whatever their `result` (leaving early still counts). Matches
on retired maps and matches with no map neither help nor hurt: a player who has played every
rotation map qualifies whatever else they have played, and one who hasn't does not. A rotation map that nobody has played yet still
counts, so until someone plays it, nobody qualifies.

**Output columns**, in this order:

| Column | Meaning |
|---|---|
| `player_id` | the player |
| `handle` | their handle, from `players` |
| `rotation_matches` | how many matches they have played on rotation maps, counting every match, repeats on the same map included (an integer) |

Return one row per qualifying player. Players who don't qualify, including players with no
matches at all, are left out. Row order doesn't matter.
