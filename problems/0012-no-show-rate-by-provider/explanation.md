## Approach

Keep only finished appointments in `WHERE status IN ('completed', 'no_show')`, so the group size
is exactly the denominator. Then count the no-shows within each provider's group and divide,
making sure the division happens in `numeric`:

```sql
ROUND(100.0 * COUNT(*) FILTER (WHERE status = 'no_show') / COUNT(*), 1) AS no_show_pct
```

`COUNT` returns `bigint`, and `bigint / bigint` is integer division in Postgres. Multiplying by
`100.0` first turns the whole expression into `numeric`. Because the filter runs before grouping,
a provider whose appointments were all cancelled or still scheduled never forms a group, so they
drop out on their own and there is no division by zero.

Averaging a 0/1 flag, `AVG(CASE WHEN status = 'no_show' THEN 1 ELSE 0 END)`, is an equally good
way to get the ratio: `AVG` of an integer returns `numeric`.

## Common mistakes

- **Integer division.** `COUNT(…) / COUNT(*) * 100` divides two `bigint`s, so 1 / 3 is 0 and
  every provider shows `0` (or `100` if every patient missed). Cast or multiply by `100.0` before
  dividing.
- **Counting cancelled appointments.** Dividing by all of a provider's rows lets cancellations
  and future bookings dilute the rate.
- **`status <> 'cancelled'`.** Still-scheduled appointments have no outcome yet, but this keeps
  them in the denominator. Filter on the statuses you want, not on the one you don't.
- **`CASE` with no `ELSE 0` inside `AVG`.** Completed visits become NULL, `AVG` skips NULLs, and
  the average of the remaining 1s is always 1: every rate is `100.0`, or NULL for a provider
  with no no-shows.
- **Rounding the ratio, then scaling.** `ROUND(ratio, 2) * 100` throws away the digit the answer
  needs: 1 in 3 becomes `33.00` instead of `33.3`. Round once, at the end.
- **Keeping providers with nothing finished.** Guarding the division with `NULLIF` avoids the
  error but still returns those providers with a NULL rate; the statement leaves them out. A
  `HAVING` on the finished count fixes it.

## In an interview

State the denominator before writing any SQL ("finished appointments: completed plus no-show")
and say why cancellations are out. Then mention integer division unprompted: it is the bug
interviewers are watching for in any rate question.
