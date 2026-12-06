---
id: 34
slug: longest-winning-streak
title: Longest winning streak in a season
difficulty: hard
categories: [gaps-islands, window-functions]
domain: gaming
ordered: true
hints:
  - Put each player's season 2502 matches in order and look for runs of wins. Matches are not one a day, so the dates themselves can't tell you whether two wins are consecutive.
  - Every match that is not a win ends a run. A running count of those non-wins, in the player's match order, stays the same for every win in one run and goes up between runs.
  - "SUM(CASE WHEN result = 'win' THEN 0 ELSE 1 END) OVER (PARTITION BY player_id ORDER BY started_at, match_id) gives that key. Keep only the wins, group by player and key, then pick each player's longest run, earliest first on ties."
added: 2026-12-06
---

Gravelpine Games wants a "hot streak" badge for arena season **2502**: for every player, their
longest run of consecutive wins in that season.

A match belongs to the season in which it **started**: season 2502 covers matches whose
`started_at` is on or after that season's `starts_at` and strictly before its `ends_at` (both in
`seasons`). Matches from other seasons don't count, and a run of wins doesn't carry over from the
previous season: it counts from the player's first match in season 2502.

Take each player's season 2502 matches in order of `started_at`; if two of a player's matches
have the same `started_at`, the one with the smaller `match_id` comes first. A **winning streak**
is a run of consecutive matches in that order whose `result` is `win`. Any other result ends the
streak: a `loss`, a `draw` and `left_early` all count as not winning. Wins on different days can
be one streak, and two wins on the same evening can be in different streaks.

Report each player's **longest** winning streak. If a player has several streaks of that same
longest length, report the **earliest** one. Players with no wins in season 2502 are left out.

**Output columns**, in this order:

| Column | Meaning |
|---|---|
| `player_id` | the player |
| `streak_length` | the number of matches in their longest winning streak (an integer) |
| `first_match_at` | the `started_at` of the streak's first match (a `timestamp`) |
| `last_match_at` | the `started_at` of the streak's last match (a `timestamp`; the same as `first_match_at` for a streak of one) |

Return one row per player with at least one win in season 2502, ordered by `streak_length`
descending, then `player_id` ascending (`ORDER BY streak_length DESC, player_id`).
