---
id: 30
slug: season-leaderboard
title: Season leaderboard with shared positions
difficulty: medium
categories: [ranking, window-functions]
domain: gaming
ordered: true
hints:
  - Rank players, not attempts. Reduce the season's attempts to one row per player with their best points first.
  - Tied players share a position and the next position skips (1, 2, 2, 4). That is RANK(), not DENSE_RANK() or ROW_NUMBER().
  - For points_behind, the score just above a player is the lowest best score that is strictly higher than theirs. Work it out per distinct score, so tied players get the same answer.
added: 2026-12-06
---

Gravelpine Games is publishing the final leaderboard for score-attack season **2503**. Players
can play as many runs as they like; each finished run is one row in `scores`, and only a
player's best run counts.

A player's **best** is the highest `points` among their attempts with `season_id = 2503`.
Attempts from other seasons don't count, and a player with no attempts in season 2503 is not on
the leaderboard.

A player's **position** is 1 plus the number of players with a strictly higher best. Players
with equal bests share a position, and the next position skips past them: bests of 900, 800,
800 and 700 get positions 1, 2, 2 and 4.

**`points_behind`** is how far the player is behind the next better score on the leaderboard:
the lowest best that is strictly higher than theirs, minus their own best. Players tied with
each other get the same value. It is NULL for every player in position 1.

**Output columns**, in this order:

| Column | Meaning |
|---|---|
| `position` | the player's leaderboard position (an integer) |
| `player_id` | the player |
| `best_points` | their best points in season 2503 |
| `points_behind` | points behind the next better best score; NULL for position 1 |

Return one row per player on the leaderboard, ordered by `position` ascending, then
`player_id` ascending (`ORDER BY position, player_id`).
