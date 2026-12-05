## Approach

Two different filters are at work, and they belong in different places. "Still works here" and
"has a department" are facts about a **row**, so they go in `WHERE` and run before grouping.
"At least 3 people" is a fact about a **group**, so it goes in `HAVING` and runs after:

```sql
WHERE left_on IS NULL AND department_id IS NOT NULL
GROUP BY department_id
HAVING COUNT(*) >= 3;
```

Because leavers are gone before grouping, `COUNT(*)` and `AVG(salary)` both see current staff
only, and `ROUND(AVG(salary), 2)` gives the average to the cent.

## Common mistakes

- **No filter on `left_on`.** Leavers inflate the headcount and their salaries move the average.
- **Filtering leavers in the aggregates but not in `HAVING`.** With `COUNT(*) FILTER (WHERE
  left_on IS NULL)` in the `SELECT` but a plain `COUNT(*) >= 3` in `HAVING`, the size rule still
  counts leavers, so a department of 2 current staff and 1 leaver gets through. Filtering rows in
  `WHERE` avoids keeping two definitions in step.
- **`> 3` instead of `>= 3`.** "At least 3" includes 3.
- **Forgetting the NULL department.** `GROUP BY` puts all NULLs in one group, so three unplaced
  new hires turn into a department with no id.
- **Not rounding, or `ROUND(AVG(salary))`.** An unrounded average such as 58716.8333… is not
  58716.83, and `ROUND` with one argument rounds to a whole number.

## In an interview

Say the order out loud: `FROM`, `WHERE`, `GROUP BY`, `HAVING`, `SELECT`. It explains why an
aggregate can't go in `WHERE` (the groups don't exist yet) and why a row condition in `WHERE` is
cheaper than one in `HAVING` (fewer rows reach the grouping).
