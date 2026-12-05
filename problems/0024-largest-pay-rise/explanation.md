## Approach

Put the previous salary on every record with `LAG`, keeping each person's history separate and
in date order:

```sql
LAG(salary) OVER (PARTITION BY employee_id ORDER BY effective_on) AS previous_salary
```

A starting salary has no previous record, so `previous_salary` is NULL there and
`new_salary > previous_salary` is not true: the same filter that drops cuts and unchanged
records also drops starting salaries. Work out the percentage in numeric (the `100.0` does it),
then keep one rise per person:

```sql
ROW_NUMBER() OVER (PARTITION BY employee_id ORDER BY pct DESC, effective_on) = 1
```

`ROW_NUMBER` with `effective_on` as the tie-breaker returns exactly one row, the earlier of two
equal rises. `DISTINCT ON (employee_id) … ORDER BY employee_id, pct DESC, effective_on` does the
same in one step.

## Common mistakes

- **`LAG` without `PARTITION BY`.** Histories run into each other: a person's starting salary is
  compared with the previous person's last salary and can look like a huge rise, and people with
  a single record show up.
- **`LAG` ordered by `record_id`.** Ids follow load order, and back-filled records were loaded
  late, so they are compared with the wrong neighbours.
- **A percentage of the new salary.** `/ new_salary` measures the rise against the wrong base:
  a rise from 40,000 to 44,000 is 10%, not 9.09%.
- **The largest amount.** Ordering by `new_salary - previous_salary` favours later rises on a
  bigger salary; a promotion from 48,000 to 60,000 (25%) is a bigger rise than 63,000 to 76,000
  (20.63%), though it is less money.
- **Integer division.** `salary` is an `int`, so `100 * (new - previous) / previous` drops the
  fraction: 13.79% becomes 13, and rises of 1.5% and 1.8% both become 1, so the wrong one can win
  the tie-break.
- **`RANK() = 1` with no tie-breaker.** Two rises with the same percentage both get rank 1, and
  the person appears twice.

A related trap: if you rank before filtering, `ORDER BY pct DESC` puts the NULL percentage of the
starting salary first, because Postgres sorts NULLs first in descending order.

## In an interview

Before using `LAG`, say what "previous" means: the same person's record just before this one in
time. That sentence gives you the `PARTITION BY` and the `ORDER BY`. Then check the column type
before dividing.
