## Approach

The histogram is the sorted list of plays, compressed. Sorting the buckets by minutes and keeping
a running total of `plays` tells you which places in that list each bucket fills: a bucket ends
at place `plays_so_far` and starts `plays` places earlier.

```sql
SUM(plays) OVER (PARTITION BY genre ORDER BY minutes_watched) AS plays_so_far
```

The running total restarts in each genre, and is ordered by minutes, not by bucket size or row
order. Next to it, `SUM(plays) OVER (PARTITION BY genre)` gives the genre's total n.

The middle places are `(n + 1) / 2` and `n / 2 + 1`, with integer division on purpose: for
n = 11 both are 6, for n = 8 they are 4 and 5. The play at place k is in the **first** bucket
whose running total reaches k, so its minutes are a `MIN` with a filter:

```sql
(  MIN(minutes_watched) FILTER (WHERE plays_so_far >= (total_plays + 1) / 2)
 + MIN(minutes_watched) FILTER (WHERE plays_so_far >= total_plays / 2 + 1)) / 2.0
```

For an odd n the two lookups return the same bucket, and the average is that value. `/ 2.0`
keeps the half. Empty buckets need no special care here: the running total doesn't rise at a
0-play bucket, so it is never the first to reach a place. A genre with no plays has n = 0, its
running total never reaches place 1, the second `MIN` is NULL and so is the sum, which is the
NULL the statement asks for, while the genre still has its row.

Why not just expand the histogram into one row per play with `generate_series(1, plays)` and call
`PERCENTILE_CONT(0.5)`? It gives the right answer, but it builds one row per play, about 2.7
million on the larger test, only to throw them away. The running-total version reads each bucket
once, so its cost depends on the number of buckets (a few hundred per genre), not the number of
plays. That's the reason to keep a histogram at all.

## Common mistakes

- **`PERCENTILE_CONT` over the bucket rows.** It takes the median of the distinct minute values,
  as if each bucket were a single play. One bucket with 48,000 plays counts the same as one with 1.
- **Only the lower middle.** "The first bucket whose running total reaches n / 2" is right for odd
  n, but for even n it returns the play at place n / 2 alone.
- **A running total across genres.** Without `PARTITION BY genre`, the running total keeps counting
  through other genres' buckets, so the places no longer belong to the genre.
- **Integer division in the average.** `(a + b) / 2` on integers turns 34.5 into 34.
- **Places n / 2 and n / 2 + 1 for every n.** For odd n that averages the middle play with the one
  just below it.
- **Averaging every bucket that overlaps the middle.** The idea is sound, but a 0-play bucket has
  an empty range, `plays_so_far - plays + 1` to `plays_so_far`, that sits right on a neighbour's
  boundary, and a careless overlap test pulls it in. Add `plays > 0`.

## In an interview

Say early that you won't expand the rows and why: the counts are large, and a histogram exists so
nobody has to. The same running-total lookup gives any percentile from a frequency table (the
first bucket whose running total reaches p × n), and it is how quantiles are read from
pre-aggregated data in most warehouses.
