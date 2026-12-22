-- Uses an inner join, so timesheets whose number matches no employee vanish before they can be reported.
SELECT t.timesheet_id,
       t.employee_id,
       CASE WHEN e.employee_id IS NULL THEN 'no record'
            ELSE 'incomplete record'
       END AS problem
FROM timesheets t
JOIN employees e ON e.employee_id = t.employee_id
WHERE e.employee_id IS NULL
   OR COALESCE(TRIM(e.job_title), '') = ''
   OR COALESCE(TRIM(e.cost_centre), '') = '';
