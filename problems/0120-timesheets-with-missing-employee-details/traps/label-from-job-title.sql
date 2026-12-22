-- Picks the label by testing the job title instead of the key, so an employee whose title is NULL is reported as having no record.
SELECT t.timesheet_id,
       t.employee_id,
       CASE WHEN e.job_title IS NULL THEN 'no record'
            ELSE 'incomplete record'
       END AS problem
FROM timesheets t
LEFT JOIN employees e ON e.employee_id = t.employee_id
WHERE e.employee_id IS NULL
   OR COALESCE(TRIM(e.job_title), '') = ''
   OR COALESCE(TRIM(e.cost_centre), '') = '';
