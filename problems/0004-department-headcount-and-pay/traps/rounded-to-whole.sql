-- ROUND(AVG(salary)) with no second argument rounds to a whole number, not to 2 decimal places.
SELECT department_id, COUNT(*) AS headcount, ROUND(AVG(salary)) AS avg_salary
FROM employees
WHERE left_on IS NULL AND department_id IS NOT NULL
GROUP BY department_id
HAVING COUNT(*) >= 3;
