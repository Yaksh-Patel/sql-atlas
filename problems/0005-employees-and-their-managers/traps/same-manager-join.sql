-- Joins manager_id to manager_id: that pairs people who share a manager (including themselves), not a person with their manager.
SELECT e.employee_id, e.full_name AS employee_name, m.full_name AS manager_name
FROM employees AS e
LEFT JOIN employees AS m ON m.manager_id = e.manager_id;
