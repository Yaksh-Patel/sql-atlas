---
id: 75
slug: first-round-pairings-by-seed
title: First-round pairings by seed
difficulty: medium
categories: [window-functions, lag-lead, self-joins]
domain: gaming
ordered: true
hints:
  - Once players withdraw, the seeds have gaps, so a seed number can't tell you who plays whom. Number each cup's remaining entrants 1, 2, 3… in seed order first.
  - With that position, the 1st plays the 2nd and the 3rd plays the 4th. Every odd position is the better seed of a match, and its opponent is the next row in the same cup. In an odd field the last odd position has no next row, and it still needs a match.
  - "LEAD(player_id) OVER (PARTITION BY tournament_id ORDER BY seed) is the next entrant. Keep the rows at an odd position; (pos + 1) / 2 is then the match number."
added: 2026-12-10
---

Gravelpine Games runs weekend **ladder cups**: small knockout tournaments for arena players. To
keep first-round matches close, a cup pairs **neighbouring seeds**: the two best seeds play each
other, then the next two, and so on down the list.

`tournament_entries` has one row per player who entered a cup. Each entry has a `seed`, fixed
when entries close: 1 is the best, and no two entries in one cup share a seed. A player who pulls
out keeps their row, with the time they withdrew in `withdrawn_at`; it is NULL for players still
in the cup. Seeds are **not renumbered** after a withdrawal, so the remaining seeds can have gaps
(1, 2, 4, 5, 7…).

Draw the first round of every cup:

- Take the cup's **remaining** entrants (`withdrawn_at` is NULL) in order of seed, best (smallest)
  first.
- Pair them by **position in that list**, not by seed number: the 1st plays the 2nd, the 3rd plays
  the 4th, and so on. Match 1 is the 1st against the 2nd, match 2 is the 3rd against the 4th.
- If the number of remaining entrants is odd, the last one (the worst remaining seed) has no
  opponent and gets a **bye**. A bye is still a match row: it has the cup's highest match number
  and no lower seed.
- Each cup is drawn on its own: match numbers start at 1 in every cup, and players from different
  cups never meet.

For example, if a cup's remaining seeds are 1, 2, 4, 5 and 7, the matches are seed 1 against
seed 2, seed 4 against seed 5, and a bye for seed 7.

**Output columns**, in this order:

| Column | Meaning |
|---|---|
| `tournament_id` | the cup |
| `match_no` | the match number within the cup (an integer, from 1) |
| `higher_seed_player` | the `player_id` of the entrant with the better (smaller) seed in the match |
| `lower_seed_player` | the `player_id` of their opponent, or NULL for a bye |

Return one row per match, byes included; a cup with nobody left in it has no rows. Order the rows
by `tournament_id`, then `match_no` (`ORDER BY tournament_id, match_no`).
