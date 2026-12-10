---
id: 97
slug: season-standing-by-region
title: Where each player sits in the season
difficulty: easy
categories: [percentiles, window-functions]
domain: gaming
ordered: false
hints:
  - Each region is its own field of players, and every player keeps their own row. A window with `PARTITION BY region`, ordered by rating from lowest to highest, gives each player their place in it.
  - Postgres has a window function for each share. One counts the players strictly below as a fraction of the others (n − 1) and gives 0 to a player with nobody else to compare with; the other counts the players at or below as a fraction of everyone (n), tied players included.
  - "PERCENT_RANK() OVER w AS share_below, CUME_DIST() OVER w AS share_at_or_below, with WINDOW w AS (PARTITION BY p.region ORDER BY r.rating)."
added: 2026-12-10
---

Gravelpine Games is closing ranked season **2503**. Each player's end-of-season screen will say
where they finished **within their own region**, in two ways: "you finished above 75% of the
other players in Europe" and "80% of Europe finished at or below you".

`season_ratings` has one row per player per season they played ranked arena in, with their
`rating` when the season closed; higher is better. `players` has each player's `region`
(`eu`, `na`, `latam` or `apac`). The table holds several seasons; only 2503 counts here.

For each player rated in season 2503, compare them with the players of **their region** rated in
2503:

- `share_below`: of the **other** players in the region, the fraction with a **lower** rating
  than theirs. Players on the same rating are not below each other. A player who is the only one
  rated in their region has nobody to compare with: their `share_below` is `0`.
- `share_at_or_below`: of **all** the region's players, themselves included, the fraction with a
  rating **lower than or equal to** theirs. Tied players count each other.

Both are fractions from 0 to 1, not percentages, and are not rounded (a floating-point number
such as `0.3333333333333333` is fine).

For example, if eu has five players rated 960, 1420, 1420, 1840 and 2210, the two players on
1420 each have `share_below` = 1 / 4 = `0.25` (one of the four others is lower) and
`share_at_or_below` = 3 / 5 = `0.6` (three of the five are at or below 1420).

**Output columns**, in this order:

| Column | Meaning |
|---|---|
| `player_id` | the player |
| `region` | their region |
| `rating` | their 2503 rating |
| `share_below` | the fraction of the other players in their region rated lower |
| `share_at_or_below` | the fraction of their region's players rated at or below them |

Return one row per player rated in season 2503. Players with no 2503 rating have no row. Row
order doesn't matter.
