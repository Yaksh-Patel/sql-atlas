---
id: 34
slug: longest-winning-streak
title: Longest winning streak in a season
difficulty: hard
categories: [gaps-islands, window-functions]
domain: gaming
ordered: true
hints:
  - Put each player's season 2502 matches in order and look for runs of wins. Matches are not one a day, so the dates can't tell you whether two wins are consecutive.
  - Every match that is not a win ends a run. A running count of those non-wins, in the player's match order, stays the same for every win in one run and goes up between runs. Keep only the wins and group by player and that count.
  - "`SUM(CASE WHEN result = 'win' THEN 0 ELSE 1 END) OVER (PARTITION BY player_id ORDER BY started_at, match_id)` is that key; the smaller key is the earlier streak."
added: 2026-12-06
---

Gravelpine Games wants a "hot streak" badge for arena season `2502`: each player's longest run of
consecutive wins in that season.

A match belongs to the season it **started** in: season 2502 covers a `started_at` from its
`starts_at` (included) up to its `ends_at` (not included), both in `seasons`. Matches from other
seasons don't count, so a run doesn't carry over from the season before.

Take each player's own season 2502 matches in order of `started_at`, and by `match_id`, lowest
first, when two share a start time. A **winning streak** is a run of consecutive matches in that
order whose `result` is `win`. Any other result (`loss`, `draw`, `left_early`) ends it. Only the
order matters, not the dates.

For example, a player's results of win, win, draw, win, win, win make two streaks, of 2 and 3,
whether the matches were played on one evening or over three weeks. Their longest is the streak
of 3.

Report each player's longest streak. If several share that length, report the earliest.

| Column | Meaning |
|---|---|
| `player_id` | the player |
| `streak_length` | the number of matches in the streak |
| `first_match_at` | the `started_at` of its first match, a timestamp |
| `last_match_at` | the `started_at` of its last match, a timestamp (the same as `first_match_at` for a streak of one) |

One row per player with at least one win in season 2502. Order by `streak_length`, longest
first, then by `player_id`.
