-- Finds unknown numbers with NOT IN, which is never true for a blank number, so those timesheets are left out.
SELECT t.timesheet_id, t.employee_id, 'no record' AS problem
FROM timesheets t
WHERE t.employee_id NOT IN (SELECT employee_id FROM employees)
UNION
SELECT t.timesheet_id, t.employee_id, 'incomplete record'
FROM timesheets t
JOIN employees e ON e.employee_id = t.employee_id
WHERE COALESCE(TRIM(e.job_title), '') = ''
UNION
SELECT t.timesheet_id, t.employee_id, 'incomplete record'
FROM timesheets t
JOIN employees e ON e.employee_id = t.employee_id
WHERE COALESCE(TRIM(e.cost_centre), '') = '';
