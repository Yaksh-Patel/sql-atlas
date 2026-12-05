-- An inner self-join drops everyone whose manager_id is NULL, including the chief executive.
SELECT e.employee_id, e.full_name AS employee_name, m.full_name AS manager_name
FROM employees AS e
JOIN employees AS m ON m.employee_id = e.manager_id;
