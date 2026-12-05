-- Uses > 3 instead of >= 3, so departments of exactly three are dropped.
SELECT department_id, COUNT(*) AS headcount, ROUND(AVG(salary), 2) AS avg_salary
FROM employees
WHERE left_on IS NULL AND department_id IS NOT NULL
GROUP BY department_id
HAVING COUNT(*) > 3;
