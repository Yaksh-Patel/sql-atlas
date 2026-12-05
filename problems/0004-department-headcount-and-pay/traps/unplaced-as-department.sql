-- Forgets that department_id can be NULL: unplaced new hires become a department of their own.
SELECT department_id, COUNT(*) AS headcount, ROUND(AVG(salary), 2) AS avg_salary
FROM employees
WHERE left_on IS NULL
GROUP BY department_id
HAVING COUNT(*) >= 3;
