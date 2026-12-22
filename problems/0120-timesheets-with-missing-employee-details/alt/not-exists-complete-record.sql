-- Turns the question round: a timesheet is fine only if a complete employee record exists for it, so keep those with none, and look the number up again to name the problem.
SELECT t.timesheet_id,
       t.employee_id,
       CASE WHEN EXISTS (SELECT 1 FROM employees e WHERE e.employee_id = t.employee_id)
            THEN 'incomplete record'
            ELSE 'no record'
       END AS problem
FROM timesheets t
WHERE NOT EXISTS (
    SELECT 1
    FROM employees e
    WHERE e.employee_id = t.employee_id
      AND TRIM(e.job_title) <> ''
      AND TRIM(e.cost_centre) <> ''
);
