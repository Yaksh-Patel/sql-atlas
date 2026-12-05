## Approach

Three steps. First reduce the season to one row per player: `MAX(points)` grouped by
`player_id`, with `WHERE season_id = 2503`. Everything after that works on players, never on
runs.

Then rank the players. Shared positions that skip afterwards (1, 2, 2, 4) are exactly what
`RANK` numbers:

```sql
RANK() OVER (ORDER BY b.best_points DESC) AS position
```

Last, the gap. The score just above a player is the next *distinct* best score, so take `LAG`
over the distinct scores rather than over the players, then join it back:

```sql
LAG(best_points) OVER (ORDER BY best_points DESC) AS points_above
```

The top score has nothing before it, so `points_above` is NULL there and the subtraction gives
NULL for everyone in position 1, as asked. A `RANGE` frame that ends one point above the current
score does the same in one pass (see the alternative solutions).

## Common mistakes

- **Ranking runs instead of players.** If `RANK` runs over the `scores` rows, the leader's six
  good runs take positions 1 to 6, and the next player lands at 7 instead of 2.
- **`ROW_NUMBER()`** never repeats a number, so two tied players get different positions, one of
  them chosen by whatever breaks the tie.
- **`DENSE_RANK()`** shares positions but doesn't skip: it gives 1, 2, 2, 3, where the
  leaderboard wants 1, 2, 2, 4.
- **The latest run as the score.** `DISTINCT ON (player_id) … ORDER BY finished_at DESC` picks
  each player's most recent run, which is often not their best.
- **No season filter.** Runs from earlier and later seasons raise players' bests and add players
  who never played season 2503.
- **`LAG` over the players.** Ordered by score then `player_id`, the second of two tied players
  sees its twin directly above and comes out 0 points behind; a second player tied for first
  gets 0 instead of NULL.

## In an interview

Say out loud which numbering a leaderboard uses before you pick a function: sports tables and
most game leaderboards use "1, 2, 2, 4" (`RANK`), while "top N distinct scores" questions want
`DENSE_RANK`. And check the grain: rank after you have one row per thing being ranked.
