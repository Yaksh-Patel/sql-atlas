---
id: 121
slug: three-modes-in-one-day
title: Players who tried three modes in one day
difficulty: easy
categories: [having, aggregation, joins, dates]
domain: gaming
ordered: false
hints:
  - Think about what one row of the answer stands for. It is a player on a day, so that pair is your group.
  - The mode and the start time are in `matches`, the players in `match_players`. Turn each start time into its date before grouping, and within each group count the different modes, so that playing one mode again adds nothing.
  - "GROUP BY mp.player_id, m.started_at::date, then HAVING COUNT(DISTINCT m.mode) >= 3."
added: 2026-12-22
---

Gravelpine Games added limited-time arena modes next to its usual ones and wants to reward the
curious: a "Sampler" badge for each day on which a player tried **three or more different modes**.

`match_players` has one row for each player in a match. Being in a match counts as playing its
`mode`, whatever the `result`, including `left_early` and matches still going on (no `ended_at` yet). A match belongs to
the date of its `started_at`, even if it ends after midnight.

Find every player and day with at least three different modes. For example, a player whose matches
on 14 June are ranked, casual, ranked and `gem_rush` earns the badge, with 3 modes. Four matches in
two modes don't earn it, and neither do two modes on one day and a third on the next.

| Column | Meaning |
|---|---|
| `player_id` | the player |
| `play_day` | the day, as a date, not a timestamp |
| `modes_played` | how many different modes they played that day |

One row per player and qualifying day, so a player who earns the badge on two days has two rows. Row
order doesn't matter.
