-- Joins in the wrong direction (m.manager_id = e.employee_id): that finds the employee's direct reports, not their manager.
SELECT e.employee_id, e.full_name AS employee_name, m.full_name AS manager_name
FROM employees AS e
LEFT JOIN employees AS m ON m.manager_id = e.employee_id;
