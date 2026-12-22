## Approach

Start from `timesheets`, because every timesheet has to be checked, and look up its employee with
a `LEFT JOIN`. A timesheet whose number matches nobody stays in the result with NULL in every
`employees` column. So does one with no number at all, since NULL never equals anything.

Then keep the rows where something is missing. A detail can be missing in three ways (NULL, an
empty string, only spaces), and one expression covers them all:

```sql
COALESCE(TRIM(e.job_title), '') = ''
```

`TRIM` turns spaces into an empty string, and `COALESCE` turns NULL into one. The same test on
`cost_centre`, joined with `OR`, finds a record with either detail missing.

To name the problem, test the employee's **key**. It is the primary key of `employees`, so it is
NULL after the join only when no row matched:

```sql
CASE WHEN e.employee_id IS NULL THEN 'no record' ELSE 'incomplete record' END
```

`e.employee_id IS NULL` in the `WHERE` is not strictly needed: with no match both details are
NULL, so the other two tests already pass. It is worth writing because it says what you mean.

## Common mistakes

- **An inner join.** It drops the timesheets with no employee before `WHERE` can look at them. The
  result still looks sensible, because the incomplete records are all there.
- **Only looking for the missing row.** A plain anti-join finds the unknown numbers and misses the
  employees who exist but have a blank detail.
- **`IS NULL` alone.** An empty string is a value, not NULL, and so is `'  '`. They look the same
  on screen, but each needs its own handling.
- **Testing a detail to choose the label.** `e.job_title IS NULL` is also true for an employee
  whose title was never filled in. Only the key tells "no row" from "a row with a gap".
- **`NOT IN` with an unknown number.** For a timesheet with no number, `NULL NOT IN (…)` is
  unknown rather than true, so the timesheet goes missing from the list.
- **Two queries glued together.** One query per detail with `UNION ALL` lists a timesheet twice
  when both details are missing.
- **The test in the `ON` clause.** Putting "the detail is blank" in the join condition makes every
  complete employee fail to match, so good timesheets come out as `no record`.

## In an interview

Say that "missing" has two meanings here, no row and a row with a gap, and ask whether blanks can
arrive as empty strings. Then mention the longer-term fix: a foreign key on `employee_id` and
`NOT NULL` plus a check on the two details would stop the bad rows at the door.
