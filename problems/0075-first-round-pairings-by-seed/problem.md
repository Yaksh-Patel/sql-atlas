---
id: 75
slug: first-round-pairings-by-seed
title: First-round pairings by seed
difficulty: medium
categories: [window-functions, lag-lead, self-joins]
domain: gaming
ordered: true
hints:
  - "Once players withdraw, the seeds have gaps, so a seed number can't tell you who plays whom. Number each cup's remaining entrants 1, 2, 3 and so on in seed order first."
  - "With that position, the 1st plays the 2nd and the 3rd plays the 4th. Every odd position is the better seed of a match, and its opponent is the next entrant in the same cup. In an odd field the last odd position has nobody after it, and it still needs a match row."
  - "LEAD(player_id) OVER (PARTITION BY tournament_id ORDER BY seed) is the next entrant. Keep the rows at an odd position; (pos + 1) / 2 is then the match number."
added: 2026-12-10
---

Gravelpine Games runs weekend ladder cups: small knockout tournaments for arena players. To keep
first-round matches close, a cup pairs neighbouring seeds: the two best seeds play each other,
then the next two, and so on down the list.

Each entry's `seed` is fixed when entries close (1 is best, and seeds are unique in a cup). A
player who pulls out keeps their row with a `withdrawn_at` time; it is blank (NULL) for players
still in. Seeds are not renumbered, so the remaining seeds can have gaps.

Draw the first round of every cup, each on its own:

- Take the cup's remaining entrants in seed order, best first.
- Pair them by position in that list, not by seed number: match 1 is the 1st against the 2nd,
  match 2 the 3rd against the 4th, and so on, starting at 1 in every cup.
- If an odd number remain, the last one gets a **bye**: still a match row, with the cup's highest
  match number and no opponent.

For example, if a cup's remaining seeds are 1, 3, 4, 6 and 9, match 1 is seed 1 against seed 3,
match 2 is seed 4 against seed 6, and match 3 is a bye for seed 9.

| Column | Meaning |
|---|---|
| `tournament_id` | the cup |
| `match_no` | the match number within the cup |
| `higher_seed_player` | the `player_id` of the entrant with the better (smaller) seed in the match |
| `lower_seed_player` | the `player_id` of their opponent; blank (NULL) for a bye |

One row per match, byes included; a cup with nobody left has no rows. Order by `tournament_id`,
then by `match_no`, both lowest first.
