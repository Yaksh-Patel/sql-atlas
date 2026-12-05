-- Right join, wrong alias: e.full_name is the employee's own name, so it appears in both columns.
SELECT e.employee_id, e.full_name AS employee_name, e.full_name AS manager_name
FROM employees AS e
LEFT JOIN employees AS m ON m.employee_id = e.manager_id;
