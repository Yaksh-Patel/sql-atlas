-- One query per detail stacked with UNION ALL, so a timesheet whose employee has both details missing is listed twice.
SELECT t.timesheet_id, t.employee_id, 'no record' AS problem
FROM timesheets t
WHERE NOT EXISTS (SELECT 1 FROM employees e WHERE e.employee_id = t.employee_id)
UNION ALL
SELECT t.timesheet_id, t.employee_id, 'incomplete record'
FROM timesheets t
JOIN employees e ON e.employee_id = t.employee_id
WHERE COALESCE(TRIM(e.job_title), '') = ''
UNION ALL
SELECT t.timesheet_id, t.employee_id, 'incomplete record'
FROM timesheets t
JOIN employees e ON e.employee_id = t.employee_id
WHERE COALESCE(TRIM(e.cost_centre), '') = '';
