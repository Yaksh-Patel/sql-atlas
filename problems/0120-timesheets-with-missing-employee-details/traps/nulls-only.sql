-- Checks for NULL only, so an empty string or a few spaces pass as filled in.
SELECT t.timesheet_id,
       t.employee_id,
       CASE WHEN e.employee_id IS NULL THEN 'no record'
            ELSE 'incomplete record'
       END AS problem
FROM timesheets t
LEFT JOIN employees e ON e.employee_id = t.employee_id
WHERE e.employee_id IS NULL
   OR e.job_title IS NULL
   OR e.cost_centre IS NULL;
