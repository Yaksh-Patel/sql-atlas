## Approach

This is **gaps and islands** over a sequence of rows: the islands are runs of wins in each
player's own match order, and the gaps are the matches they didn't win.

1. Keep the season 2502 matches (`started_at >= starts_at AND started_at < ends_at`) with each
   player's result.
2. Give every run of wins a shared key. A running count of the non-wins so far does it: it
   doesn't move while the player keeps winning, and goes up by one at every loss, draw or early
   exit.
3. Keep only the wins and group by player and key: each group is one streak, with its length and
   its first and last `started_at`.
4. Keep each player's longest streak, the earliest on ties, and sort.

The key is the line that does the work:

```sql
SUM(CASE WHEN result = 'win' THEN 0 ELSE 1 END)
    OVER (PARTITION BY player_id ORDER BY started_at, match_id) AS streak_key
```

For the results win, win, draw, win, win, win the keys are 0, 0, 1, 1, 1, 1. Dropping the draw
leaves two groups of wins: key 0 (two matches) and key 1 (three). The key only grows along the
player's matches, so on a tie the smaller key is the earlier streak.

The classic alternative is the difference of two row numbers: a match's position among all the
player's matches minus its position among the player's matches with the same result is constant
along a run of wins.

```sql
ROW_NUMBER() OVER (PARTITION BY player_id ORDER BY started_at, match_id)
  - ROW_NUMBER() OVER (PARTITION BY player_id, result ORDER BY started_at, match_id) AS grp
```

## Common mistakes

- **Date minus row number.** That trick (from consecutive-day streaks) needs exactly one row per
  date. Here three wins in one evening get three row numbers on one date and split apart, and
  wins on three consecutive days join up even with a loss between them.
- **Numbering results across all players.** If the second `ROW_NUMBER` is partitioned by
  `result` alone, every player's wins share one count, so another player's win in between breaks
  a streak that is really unbroken. Both row numbers must be per player.
- **Only losses break a streak.** Counting `result = 'loss'` as the group key lets a draw or an
  early exit sit inside a streak; once the wins are filtered out, the runs on both sides join.
- **Counting all wins.** `COUNT(*)` of wins per player is their season total, not their longest
  run.
- **Breaking ties the wrong way**, keeping the latest of equally long streaks instead of the
  earliest.
- **`BETWEEN starts_at AND ends_at`.** It includes `ends_at`, which is the first moment of the
  next season, so a match starting exactly then is counted in 2502 as well as in 2503.

## In an interview

Ask what breaks a streak before writing anything: whether draws and abandoned matches count as
neutral or as a break changes the answer. Then check that the row order is fully defined: with
two matches at the same `started_at`, ordering by time alone lets the database pick the order,
and a streak can come out different from one run to the next.
