## Approach

This is a "keep the groups where…" question, so the rules go in `HAVING`. `WHERE` only picks
the quarter's reports; then each community is one group, and each rule is an aggregate over it:

```sql
HAVING COUNT(*) >= 5
   AND COUNT(*) FILTER (WHERE r.resolved_at <= r.reported_at + interval '24 hours') >= 0.9 * COUNT(*)
   AND bool_and(COALESCE(r.resolved_at, timestamp '2025-10-02 00:00:00') <= r.reported_at + interval '72 hours')
```

The open reports are the whole difficulty. For an open report `resolved_at` is NULL, so the
`FILTER` condition is NULL, not true, and the report is not counted as quick: exactly what the
statement asks. It still counts in `COUNT(*)`, so it pulls the share down. For the 72-hour rule
the opposite default is needed: an open report must be judged, so `COALESCE` gives it the
cut-off as its end time. Without it the comparison would be NULL, and `bool_and` (like `MAX`
and every aggregate except `COUNT(*)`) skips NULLs.

Comparing `quick >= 0.9 * COUNT(*)` keeps the arithmetic exact: `0.9` is a `numeric`, so 9 of 10
is exactly 90% and passes. The percentage in the output is `ROUND(100.0 * quick / COUNT(*), 1)`;
the `100.0` makes the division numeric.

The alternatives flag each report once in a CTE and use `AVG` and `MAX(wait)`, or use
`SUM(CASE …)` with a `NOT EXISTS` for the 72-hour rule.

## Common mistakes

- **Integer division.** `COUNT(…) / COUNT(*)` divides two integers, so any share below 100%
  comes out as 0. Multiply by `100.0` first, or compare against `0.9 * COUNT(*)`.
- **`WHERE resolved_at IS NOT NULL`.** Dropping open reports makes the share look better,
  shrinks the report count, and hides a report that has been open for weeks.
- **`bool_and(resolved_at - reported_at <= interval '72 hours')`.** For an open report the
  difference is NULL, `bool_and` ignores it, and a forgotten report never breaks the rule.
- **Counting the slow ones and subtracting.** `COUNT(*) - COUNT(*) FILTER (WHERE resolved_at -
  reported_at > interval '24 hours')` treats an open report as quick, because NULL is not
  greater than 24 hours either.
- **The 72-hour rule in `WHERE`.** Filtering out the slow reports doesn't rule the community
  out; it removes the evidence and raises its share.
- **Strict comparisons.** `<` for 24 or 72 hours, or `> 0.9`, fails the exact cases the
  statement says pass.

## In an interview

Say out loud what an open report should mean for each rule before writing it: here it is "not
quick" for one rule and "waited until now" for the other. NULL gives you neither by default, so
each rule needs its own decision. Mention also that `0.9 * COUNT(*)` avoids both integer
division and rounding the share before comparing it.
