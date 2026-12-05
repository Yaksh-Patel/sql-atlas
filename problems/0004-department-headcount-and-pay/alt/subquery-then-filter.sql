-- Aggregates current staff in a subquery, then filters the department rows in the outer WHERE; a cast to numeric(10,2) rounds the same way as ROUND(…, 2).
SELECT department_id, headcount, avg_salary
FROM (
    SELECT department_id, COUNT(*) AS headcount, AVG(salary)::numeric(10,2) AS avg_salary
    FROM employees
    WHERE left_on IS NULL AND department_id IS NOT NULL
    GROUP BY department_id
) AS d
WHERE headcount >= 3;
