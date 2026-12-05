-- Keeps every row and filters inside each aggregate with FILTER, including the one in HAVING.
SELECT department_id,
       COUNT(*) FILTER (WHERE left_on IS NULL)                  AS headcount,
       ROUND(AVG(salary) FILTER (WHERE left_on IS NULL), 2)     AS avg_salary
FROM employees
WHERE department_id IS NOT NULL
GROUP BY department_id
HAVING COUNT(*) FILTER (WHERE left_on IS NULL) >= 3;
