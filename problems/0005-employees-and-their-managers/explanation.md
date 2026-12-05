## Approach

Use `employees` twice: once as the employee (`e`) and once as the manager (`m`). The link runs
from the employee's `manager_id` to the manager's `employee_id`, and it has to be a `LEFT JOIN`
so that people with no manager keep their row:

```sql
FROM employees AS e
LEFT JOIN employees AS m ON m.employee_id = e.manager_id
```

When `e.manager_id` is NULL nothing matches, so `m.full_name` comes back NULL, which is exactly
what the statement asks for. Since `employee_id` is unique, each employee matches at most one
manager and the join can't repeat rows.

## Common mistakes

- **An inner join.** `JOIN` keeps only matched rows, so the chief executive and anyone else
  with a NULL `manager_id` disappear.
- **Joining in the wrong direction.** `m.manager_id = e.employee_id` finds the people who report
  *to* `e`: managers get one row per report and everyone else gets NULL.
- **Joining `manager_id` to `manager_id`.** That pairs colleagues who share a manager, each
  person with themselves included, so rows repeat and the names are wrong.
- **Picking the name from the wrong alias.** `e.full_name AS manager_name` repeats the
  employee's own name. With a self-join, read every column through its alias.
- **`manager_id = NULL`.** A comparison with NULL is never true, so the rows meant to add the
  chief executive back find nothing. Test for missing values with `IS NULL`.

## In an interview

Name the aliases after their roles (`e` and `m`, or `emp` and `mgr`) and say which side keeps
unmatched rows. A follow-up is often "now show the whole chain up to the top", which needs a
recursive CTE.
