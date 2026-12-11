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
  - A player qualifies when the number of different rotation maps they have played equals the number of maps in rotation. Take that number from `maps` rather than reading it off the data, and count maps, not matches.
  - "`HAVING COUNT(DISTINCT m.map_id) = (SELECT COUNT(*) FROM maps WHERE in_rotation)`"
added: 2026-12-06
---

Gravelpine Games is giving a "Cartographer" banner to every player who has played at least one
arena match on **every map in the current rotation**.

`maps` lists every map the game has ever had; those with `in_rotation` set to `true` make up the
current rotation (there is always at least one). Old matches on retired maps are still in
`matches`, and custom lobbies on levels built by players have no map (a blank `map_id`).

A player has **played** a map if they appear in `match_players` for a match on it, whatever the
`mode` and whatever their `result`. Matches on retired maps or with no map neither help nor hurt.
A rotation map that nobody has played yet still counts, so until someone plays it, nobody
qualifies.

For example, with maps 1 to 4 in rotation and map 5 retired, a player with matches on maps 1, 2,
3, 4 and 1 again qualifies, with 5 rotation matches. One with matches on maps 1, 2, 5 and 1
again does not.

List the players who qualify.

| Column | Meaning |
|---|---|
| `player_id` | the player |
| `handle` | their handle, from `players` |
| `rotation_matches` | the number of matches they played on rotation maps, repeats on the same map included |

One row per qualifying player. Row order doesn't matter.
