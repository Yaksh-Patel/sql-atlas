## Approach

Each player keeps their own row and is measured against a group of rows, so this is a window
function, partitioned by region and ordered by rating from lowest to highest. Postgres has one
function for each share:

```sql
PERCENT_RANK() OVER w AS share_below,
CUME_DIST()    OVER w AS share_at_or_below
...
WINDOW w AS (PARTITION BY p.region ORDER BY r.rating)
```

- `PERCENT_RANK()` is `(rank − 1) / (n − 1)`. `rank − 1` is the number of players strictly
  below (ties get the same rank), and `n − 1` is everyone else in the partition. For a partition
  of one row Postgres returns 0 instead of dividing by zero.
- `CUME_DIST()` is the number of rows at or before the current row **and its peers** (rows with
  the same rating), divided by `n`. Tied players all count each other, so they share a value, and
  the highest-rated player always gets 1.

The `WINDOW w AS (…)` clause just saves writing the same `OVER (…)` twice. Filter on
`season_id = 2503` in `WHERE`: it runs before the window, so other seasons never enter the
comparison.

You can also build both from counts: `RANK()` with `NULLIF(COUNT(*) OVER (PARTITION BY region) -
1, 0)` and `COALESCE(…, 0)`, and `COUNT(*) OVER w`, whose default frame ends after the last
player tied with the current one. Or join the season's rated players to each other within a
region and count with `FILTER`.

## Common mistakes

- **The two functions swapped.** `CUME_DIST` counts the player themselves and their ties, so it
  is never 0; `PERCENT_RANK` counts only those strictly below, so the lowest player gets 0. Read
  the definitions: "of the other players, rated lower" is `PERCENT_RANK`.
- **Ordering highest first.** A leaderboard sorts by `rating DESC`, but then both functions
  count the players rated *higher*. The order of the window decides what "below" means.
- **No `PARTITION BY region`.** Every player is compared with the whole season, so a strong
  region pushes its players up the list and a weak one pulls its players down.
- **No season filter.** Other seasons join in: players appear once per season, and this
  season's ratings are compared with last season's.
- **`ROW_NUMBER()` in a hand-made formula.** It never repeats a number, so two players on the
  same rating get different shares, depending on which one Postgres happens to put first.
- **`(rank − 1) / (count − 1)` by hand.** It gives the right numbers until a region has a single
  rated player, and then the query fails with a division by zero. `PERCENT_RANK` already defines
  that case as 0; if you write the formula yourself, wrap the divisor in `NULLIF(…, 0)` and the
  result in `COALESCE(…, 0)`.

## In an interview

Say which percentile you mean before computing one. "Better than 75% of the others" (strictly below,
out of the others) and "80% are at or below you" (out of everyone) differ exactly where ties
and tiny groups are, and those are the cases a product manager will be asked about. Mention what
happens to a group of one: `PERCENT_RANK` gives 0, `CUME_DIST` gives 1.
