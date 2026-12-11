-- Counts distinct names: two current staff with the same name in a department count once.
SELECT department_id, COUNT(DISTINCT full_name) AS headcount, ROUND(AVG(salary), 2) AS avg_salary
FROM employees
WHERE left_on IS NULL AND department_id IS NOT NULL
GROUP BY department_id
HAVING COUNT(DISTINCT full_name) >= 3;
