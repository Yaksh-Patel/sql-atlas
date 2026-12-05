-- One average per department_id in a CTE, joined back to current staff on the id.
WITH dept_avg AS (
    SELECT department_id, AVG(salary) AS avg_salary
    FROM employees
    WHERE left_on IS NULL AND department_id IS NOT NULL
    GROUP BY department_id
)
SELECT d.department_id, d.name AS department_name, e.employee_id, e.full_name, e.salary,
       ROUND(a.avg_salary, 2) AS department_avg,
       ROUND(e.salary - a.avg_salary, 2) AS above_by
FROM employees e
JOIN dept_avg a ON a.department_id = e.department_id
JOIN departments d ON d.department_id = e.department_id
WHERE e.left_on IS NULL
  AND e.salary > a.avg_salary;
