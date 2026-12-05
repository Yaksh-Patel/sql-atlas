-- Compares everyone with the company-wide average instead of their own department's.
WITH company AS (
    SELECT AVG(salary) AS avg_salary FROM employees WHERE left_on IS NULL
)
SELECT d.department_id, d.name AS department_name, e.employee_id, e.full_name, e.salary,
       ROUND(c.avg_salary, 2) AS department_avg,
       ROUND(e.salary - c.avg_salary, 2) AS above_by
FROM employees e
JOIN departments d ON d.department_id = e.department_id
CROSS JOIN company c
WHERE e.left_on IS NULL
  AND e.salary > c.avg_salary;
