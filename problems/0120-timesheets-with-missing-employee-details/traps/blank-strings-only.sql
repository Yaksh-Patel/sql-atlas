-- Compares the trimmed text with an empty string and forgets that NULL never equals it, so details that are NULL are missed.
SELECT t.timesheet_id,
       t.employee_id,
       CASE WHEN e.employee_id IS NULL THEN 'no record'
            ELSE 'incomplete record'
       END AS problem
FROM timesheets t
LEFT JOIN employees e ON e.employee_id = t.employee_id
WHERE e.employee_id IS NULL
   OR TRIM(e.job_title) = ''
   OR TRIM(e.cost_centre) = '';
