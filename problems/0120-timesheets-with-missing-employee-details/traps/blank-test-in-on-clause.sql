-- Puts the blank test in the join condition, so complete employees fail to match and good timesheets are reported as having no record.
SELECT t.timesheet_id,
       t.employee_id,
       CASE WHEN e.employee_id IS NULL THEN 'no record'
            ELSE 'incomplete record'
       END AS problem
FROM timesheets t
LEFT JOIN employees e
       ON e.employee_id = t.employee_id
      AND (COALESCE(TRIM(e.job_title), '') = '' OR COALESCE(TRIM(e.cost_centre), '') = '');
