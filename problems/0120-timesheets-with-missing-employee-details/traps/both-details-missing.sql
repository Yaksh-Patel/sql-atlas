-- Wants both details missing, so a record with only one gap is not reported.
SELECT t.timesheet_id,
       t.employee_id,
       CASE WHEN e.employee_id IS NULL THEN 'no record'
            ELSE 'incomplete record'
       END AS problem
FROM timesheets t
LEFT JOIN employees e ON e.employee_id = t.employee_id
WHERE e.employee_id IS NULL
   OR (COALESCE(TRIM(e.job_title), '') = ''
  AND COALESCE(TRIM(e.cost_centre), '') = '');
