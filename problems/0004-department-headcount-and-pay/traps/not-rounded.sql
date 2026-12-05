-- Leaves the average unrounded: 58716.833333… is not 58716.83.
SELECT department_id, COUNT(*) AS headcount, AVG(salary) AS avg_salary
FROM employees
WHERE left_on IS NULL AND department_id IS NOT NULL
GROUP BY department_id
HAVING COUNT(*) >= 3;
