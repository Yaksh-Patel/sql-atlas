-- Builds the two lists separately, unknown numbers with an anti-join and gaps with an inner join, then stacks them; no timesheet can be in both.
SELECT t.timesheet_id, t.employee_id, 'no record' AS problem
FROM timesheets t
LEFT JOIN employees e ON e.employee_id = t.employee_id
WHERE e.employee_id IS NULL
UNION ALL
SELECT t.timesheet_id, t.employee_id, 'incomplete record'
FROM timesheets t
JOIN employees e ON e.employee_id = t.employee_id
WHERE NULLIF(TRIM(e.job_title), '') IS NULL
   OR NULLIF(TRIM(e.cost_centre), '') IS NULL;
