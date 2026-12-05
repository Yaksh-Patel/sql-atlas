-- Filters leavers inside the aggregates but not in HAVING: the size rule still counts people who have left.
SELECT department_id,
       COUNT(*) FILTER (WHERE left_on IS NULL)              AS headcount,
       ROUND(AVG(salary) FILTER (WHERE left_on IS NULL), 2) AS avg_salary
FROM employees
WHERE department_id IS NOT NULL
GROUP BY department_id
HAVING COUNT(*) >= 3;
