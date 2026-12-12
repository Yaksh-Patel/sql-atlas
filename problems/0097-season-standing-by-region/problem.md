---
id: 97
slug: season-standing-by-region
title: Where each player sits in the season
difficulty: easy
categories: [percentiles, window-functions]
domain: gaming
ordered: false
hints:
  - Each region is its own field of players, and every player keeps their own row. A window function split by region, ordered by rating from lowest to highest, gives each player their place in it.
  - Postgres has a window function for each share. One counts the players strictly below as a fraction of the others (n − 1) and gives 0 to a player with nobody else to compare with; the other counts the players at or below as a fraction of everyone (n), tied players included.
  - "PERCENT_RANK() OVER w AS share_below, CUME_DIST() OVER w AS share_at_or_below, with WINDOW w AS (PARTITION BY p.region ORDER BY r.rating)."
added: 2026-12-10
---

Gravelpine Games is closing ranked season **2503**, and each player's end-of-season screen will
say where they finished **within their own region**: "you finished above 75% of the other players
in Europe".

`season_ratings` holds several seasons; only 2503 counts here. A higher `rating` is better.

| Column | Meaning |
|---|---|
| `player_id` | the player |
| `region` | their region, from `players` |
| `rating` | their 2503 rating |
| `share_below` | of the **other** players in their region rated in 2503, the fraction rated lower; 0 for a player alone in their region |
| `share_at_or_below` | of **all** their region's players rated in 2503, themselves included, the fraction rated at or below them |

Both shares are fractions from 0 to 1, not percentages, and are not rounded. For example, in a
region of four players rated 1000, 1200, 1200 and 1500, each player on 1200 has a share below of
1 in 3 (0.333…) and a share at or below of 3 in 4 (0.75).

One row per player rated in season 2503. Row order doesn't matter.
