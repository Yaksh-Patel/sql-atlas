-- Looks the manager up with a correlated subquery; it returns NULL when there is no match, like a LEFT JOIN.
SELECT e.employee_id,
       e.full_name AS employee_name,
       (SELECT m.full_name FROM employees AS m WHERE m.employee_id = e.manager_id) AS manager_name
FROM employees AS e;
