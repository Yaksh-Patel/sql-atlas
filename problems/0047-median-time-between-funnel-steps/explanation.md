## Approach

Get to one row per visitor first. Conditional `MIN`s pick the first event of each step in a
single pass over the table:

```sql
MIN(occurred_at) FILTER (WHERE event_type = 'signup') AS signed_up_at
```

Every rule is now a comparison inside that row. Keep the visitors who signed up in order and in
time (`signed_up_at >= clicked_at AND signed_up_at <= clicked_at + INTERVAL '7 days'`); that set
is the click-to-signup population. The signup-to-purchase population is the same set with two
more conditions: `purchased_at >= signed_up_at` and `purchased_at <= clicked_at + INTERVAL '7 days'`.
A NULL time fails every comparison, so visitors who skipped a step drop out without any extra
code.

Each transition is then one aggregate, and two of them joined with `UNION ALL` give exactly two
rows. An aggregate with no `GROUP BY` returns a row even over no input, with `COUNT(*)` 0 and a
NULL median, which is what the statement asks for. The median of the gaps, in minutes:

```sql
ROUND(PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY EXTRACT(EPOCH FROM signed_up_at - clicked_at) / 60)::numeric, 1)
```

`EXTRACT(EPOCH FROM interval)` is the whole gap in seconds. `PERCENTILE_CONT` returns
`double precision`, so cast to `numeric` before `ROUND(…, 1)`. It also accepts intervals
directly: take the median of `signed_up_at - clicked_at` and convert only the result.

## Common mistakes

- **The average.** Most visitors move on within minutes, but a few take days, and the mean
  follows them. That is the reason to report a median.
- **`PERCENTILE_DISC`.** It returns a real gap from the list, the lower of the two middle ones
  when the count is even, instead of the mean of the two.
- **Not checking the order.** With only `T2 <= T1 + 7 days`, a visitor who signed up first and
  clicked an ad later passes, with a negative gap. Same for a guest purchase before the signup.
- **`<` at the end of the window.** A step exactly 7 days after the click is inside it.
- **Each transition on its own.** Checking signup-to-purchase only against the signup counts
  visitors who never clicked an ad, and measures the 7 days from the wrong step. The funnel starts
  at the first click, and so does the window.
- **Joining every event.** Joining all clicks to all later signups (and on to all purchases)
  instead of the first of each turns one visitor with three clicks into three gaps, and
  `COUNT(*)` counts pairs, not visitors.
- **`EXTRACT(MINUTE FROM …)`.** It returns only the minutes field of the interval (0 to 59), so
  a gap of 2 hours 5 minutes comes out as 5. Use the epoch and divide by 60.

## In an interview

Ask which events define each step (first occurrence or any), where the time window starts, and
whether a visitor who drops out still counts for the earlier transitions. Then say why the median
fits: time-to-convert data has a long tail, and the mean says more about the slowest few than the
typical visitor.
