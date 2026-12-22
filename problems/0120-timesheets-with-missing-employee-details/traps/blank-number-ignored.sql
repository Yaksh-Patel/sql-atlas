-- Skips timesheets with no employee number, though nobody can be found for them either.
SELECT t.timesheet_id,
       t.employee_id,
       CASE WHEN e.employee_id IS NULL THEN 'no record'
            ELSE 'incomplete record'
       END AS problem
FROM timesheets t
LEFT JOIN employees e ON e.employee_id = t.employee_id
WHERE t.employee_id IS NOT NULL
  AND (e.employee_id IS NULL
   OR COALESCE(TRIM(e.job_title), '') = ''
   OR COALESCE(TRIM(e.cost_centre), '') = '');
