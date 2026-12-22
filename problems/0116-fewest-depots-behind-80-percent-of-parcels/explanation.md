## Approach

To reach a target with as few depots as possible, take the largest first. So this is a running total
in descending order, stopped at the first depot that reaches 80%.

**One row per depot per week.** The table is daily, so add it up first, with
`date_trunc('week', volume_date)::date` as the week. Postgres weeks start on Monday, and the
truncated date keeps weeks of different years apart.

**Running total, largest first.** Within each week, number the depots and add them up:

```sql
SUM(parcels) OVER (PARTITION BY week_start ORDER BY parcels DESC, depot_id) AS running
```

`depot_id` doesn't change the answer; it makes the running total go up one depot at a time. With
`parcels DESC` alone, the default frame treats equal volumes as one step and adds them all at once.

**Where to stop.** Every depot from the crossing point on has a running total of at least 80%, so the
crossing depot is the first of those. After `WHERE running >= 0.8 * total`, the smallest position is
the count and the smallest running total is what those depots cover.

You can also count from the other side: a depot is needed when the depots *ahead* of it haven't
reached 80% yet, so count the rows where `running - parcels < 0.8 * total`.

## Common mistakes

- **Keeping rows at or under 80%.** `running <= 0.8 * total` is the filter for "what fits under a
  limit" (0068, the first van). Here the depot that crosses the line is needed too. Dropping it
  leaves a group that falls short, and a week where one depot has 85% disappears altogether.
- **Going one too far at exactly 80%.** "At least 80%" is met at 80%. Asking for more than 80%, or
  counting depots whose predecessors are *at* 80%, adds a depot that isn't needed.
- **Letting ties move together.** With volumes of 500, 250 and 250, ordering by volume alone gives
  running totals of 500, 1000 and 1000, so the second depot seems to reach 100% when it reaches 75%.
- **Rounding first.** 79.96% rounds to 80.0 but isn't 80%. Compare exact numbers and round only the
  reported column.
- **Ranking daily rows.** Without the weekly total per depot, the running total counts depot-days,
  so one depot can be counted several times.
- **One ranking for all weeks.** The largest depots change. Leaving out `PARTITION BY`, or ordering
  every week by all-time volume, gives groups that aren't the smallest.
- **Weeks by number.** `EXTRACT(WEEK …)` puts week 10 of two years together, and adding the
  calendar year splits the week that contains New Year.

## In an interview

This is a Pareto question. Say what happens at the threshold before you write it: is the item that
crosses the line in or out, and does exactly 80% count? Then mention ties: which of two equal depots
comes first doesn't matter for the count, but the running total still has to add them one at a time.
