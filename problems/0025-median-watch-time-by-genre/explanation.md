## Approach

Join each play to its title for the genre, drop plays of unknown length in `WHERE`, group by genre,
and let the ordered-set aggregate `PERCENTILE_CONT` do the interpolation:

```sql
ROUND((PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY p.seconds_watched) / 60)::numeric, 2) AS median_minutes
```

`PERCENTILE_CONT(p)` is exactly the definition in the statement: position 1 + p × (n − 1) in the
sorted list, interpolated between neighbours. The 90th percentile is the same line with `0.9`.

It returns `double precision`, and Postgres has no `ROUND(double precision, integer)`, so
`ROUND(PERCENTILE_CONT(…) …, 2)` fails with "function round(double precision, integer) does not
exist". Cast to `numeric` first, as above. Dividing by 60 before or after the percentile gives the
same answer, because interpolation is linear; what matters is that the division is not integer
division.

Filtering in `WHERE` keeps `COUNT(*)` honest and removes a genre whose plays are all of unknown
length. Joining `titles` can't multiply plays here, because each title has one genre.

## Common mistakes

- **`AVG` instead of the median.** The average is pulled up by a couple of multi-hour sessions; the
  median isn't. They only agree when the durations are symmetric.
- **`PERCENTILE_DISC`.** It returns an actual value from the list, the first one whose cumulative
  share reaches p, instead of interpolating. With an even number of plays its median is the lower
  middle value, not the mean of the two, and its 90th percentile jumps to a neighbour.
- **`ORDER BY p.seconds_watched / 60`.** Both sides are integers, so each play is cut down to
  whole minutes before the percentile is taken: 2,950 seconds becomes 49 minutes, not 49.17.
  Divide by `60.0`, or divide the result.
- **Per-viewer totals.** Summing each viewer's time first answers a different question ("how long
  does a typical viewer spend in the genre"). The statement asks about single plays, and one viewer's
  many short plays should count many times.
- **`COALESCE(seconds_watched, 0)`.** An unknown duration is not a zero-second play. It adds plays
  that should not be counted and drags both percentiles down.
- **Relying on the aggregate to skip NULLs.** `PERCENTILE_CONT` does ignore NULLs, but `COUNT(*)`
  does not, and a genre whose plays are all unknown still gets a row with NULL percentiles.

## In an interview

Say which median you mean before writing it. "Median" with an even count is ambiguous between the
interpolated and the lower-middle value, and `PERCENTILE_CONT` versus `PERCENTILE_DISC` is that
choice. Also mention that percentiles don't add up: you can't combine per-title medians into a
genre median, which is why this one is computed straight from the plays.
