-- Adds the people with no manager back with manager_id = NULL, which is never true: use IS NULL.
SELECT e.employee_id, e.full_name AS employee_name, m.full_name AS manager_name
FROM employees AS e
JOIN employees AS m ON m.employee_id = e.manager_id
UNION ALL
SELECT employee_id, full_name, NULL
FROM employees
WHERE manager_id = NULL;
