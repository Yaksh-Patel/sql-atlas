---
id: 30
slug: season-leaderboard
title: Season leaderboard with shared positions
difficulty: medium
categories: [ranking, window-functions]
domain: gaming
ordered: true
hints:
  - Rank players, not runs. First reduce the season to one row per player, holding their best points.
  - Tied players share a position and the next one skips (1, 2, 2, 4). For the gap, work over the distinct best scores rather than the players, so tied players see the same score above them.
  - "`RANK() OVER (ORDER BY best_points DESC)` gives the position; over the distinct bests, `LAG(best_points) OVER (ORDER BY best_points DESC)` gives the score just above."
added: 2026-12-06
---

Gravelpine Games is publishing the final leaderboard for score-attack season `2503`. Each
finished run is a row in `scores`. Players can play as many runs as they like, and only their
best counts.

A player's **best** is their highest `points` in season 2503. Runs from other seasons don't
count, and a player with no run in season 2503 is not on the leaderboard.

A player's **position** is 1 plus the number of players with a strictly higher best, so tied
players share a position and the next one skips. Their **points behind** is the gap to the next
better best on the board: the lowest best strictly higher than theirs, minus their own. For
example, bests of 900, 800, 800 and 700 get positions 1, 2, 2 and 4, and points behind of
blank, 100, 100 and 100.

Build the leaderboard.

| Column | Meaning |
|---|---|
| `position` | the player's position, a whole number |
| `player_id` | the player |
| `best_points` | their best points in season 2503 |
| `points_behind` | points behind the next better best; blank (NULL) for everyone in position 1 |

One row per player on the leaderboard. Order by `position`, lowest first, then by `player_id`.
