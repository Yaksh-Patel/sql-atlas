## Approach

Group by release and let Postgres's ordered-set aggregate do the percentile:

```sql
ROUND((PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY load_ms))::numeric, 1) AS median_ms
```

`PERCENTILE_CONT(p)` is exactly the rule in the statement: position 1 + p × (n − 1) in the sorted
list, interpolated between neighbours. The 90th percentile is the same line with `0.9`. It
returns `double precision`, and Postgres has no two-argument `ROUND` for that type, so cast to
`numeric` before rounding.

Like other aggregates, `PERCENTILE_CONT` skips NULLs, so timeouts drop out of the percentiles on
their own, and a release with nothing but timeouts gets NULL. The two counts come from the
difference between `COUNT(load_ms)`, which skips NULLs, and `COUNT(*)`, which doesn't:

```sql
COUNT(load_ms) AS timed_loads,
COUNT(*) - COUNT(load_ms) AS timeouts
```

Leaving the NULLs in the table rather than filtering them in `WHERE` is what keeps the
all-timeout release and its timeout count.

## Common mistakes

- **`PERCENTILE_DISC`.** It returns a real value from the list (the first whose share of loads
  reaches p) instead of interpolating. With an even number of loads its median is the lower of the
  two middle values.
- **`AVG` as the median.** One 19-second load moves the average by seconds and the median by
  almost nothing. That's the whole reason to use the median for load times.
- **`COALESCE(load_ms, 0)`.** A timeout is the slowest possible experience, not a 0 ms load.
  Turning it into 0 moves every percentile down, the opposite of the truth.
- **`COUNT(*)` for timed loads.** It counts timeouts as timed.
- **`WHERE load_ms IS NOT NULL`.** The percentiles come out right, but the timeouts column is
  always 0 and a release whose loads all timed out vanishes.
- **Casting to `int`.** `::int` rounds to whole milliseconds; the statement asks for 1 decimal
  place.

## In an interview

Say what you'll do with the timeouts before writing anything. Leaving them out of the
percentiles is the usual choice, but it makes a release that times out a lot look faster than it
is, which is why the timeout count sits beside the percentiles. Mention too that you'd say which
median you mean (interpolated or a real value) when the count is even.
