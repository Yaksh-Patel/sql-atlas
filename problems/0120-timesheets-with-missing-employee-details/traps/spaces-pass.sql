-- Catches NULL and the empty string but not a value made only of spaces.
SELECT t.timesheet_id,
       t.employee_id,
       CASE WHEN e.employee_id IS NULL THEN 'no record'
            ELSE 'incomplete record'
       END AS problem
FROM timesheets t
LEFT JOIN employees e ON e.employee_id = t.employee_id
WHERE e.employee_id IS NULL
   OR COALESCE(e.job_title, '') = ''
   OR COALESCE(e.cost_centre, '') = '';
