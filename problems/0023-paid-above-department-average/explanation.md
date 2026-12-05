## Approach

Keep only current staff who have a department, then let a window function put each department's
average on every row:

```sql
AVG(salary) OVER (PARTITION BY department_id) AS dept_avg
```

The order matters. A window function runs after the `WHERE` of its own `SELECT`, so with
`WHERE left_on IS NULL` in that same `SELECT`, leavers are gone before the average is taken. An
outer query then keeps `salary > dept_avg` and joins `departments` on `department_id` for the
name. The comparison and the gap use the exact average; only the output columns are rounded.

A correlated subquery (`SELECT AVG(salary) … WHERE e2.department_id = e.department_id AND
e2.left_on IS NULL`) or a `GROUP BY department_id` CTE joined back on the id give the same
answer.

## Common mistakes

- **The company-wide average.** One number for everybody: a well-paid department looks like a
  department of high earners, and a modest one has nobody above average.
- **Leavers in the average.** Filtering leavers out of the output but not out of the average
  lets a departed senior raise the bar, or a departed junior lower it.
- **The window computed before the filter.** If the `AVG() OVER` sits in a CTE over every row and
  leavers are only filtered in the outer query, the average already includes them. Here the
  filter has to come first.
- **Leavers in the output.** The average can be right and the result still wrong if leavers paid
  above it are not filtered out of the people returned.
- **Joining on the department name.** Engineering in Leeds and Engineering in Bristol share a
  name. Keyed by name, each person matches both departments' averages: they appear twice, and
  are compared with the wrong one.
- **`>=` instead of `>`.** The only person in a department is paid exactly its average, and so is
  everyone in a department with equal pay. None of them is *above* it.

## In an interview

Say which population the average is over before writing any SQL ("current staff of the same
department"), then check that the filter you write runs before the average does. Mention that
ids, not names, are the join keys.
