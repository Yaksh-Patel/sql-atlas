-- Collapses to one row per employee number, so a second week from the same person is lost.
SELECT DISTINCT ON (t.employee_id)
       t.timesheet_id,
       t.employee_id,
       CASE WHEN e.employee_id IS NULL THEN 'no record'
            ELSE 'incomplete record'
       END AS problem
FROM timesheets t
LEFT JOIN employees e ON e.employee_id = t.employee_id
WHERE e.employee_id IS NULL
   OR COALESCE(TRIM(e.job_title), '') = ''
   OR COALESCE(TRIM(e.cost_centre), '') = ''
ORDER BY t.employee_id, t.timesheet_id;
