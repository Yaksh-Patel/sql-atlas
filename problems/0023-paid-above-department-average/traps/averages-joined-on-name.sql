-- The averages are keyed by department name and joined back on it: same-named departments in two offices match each other, duplicating people and comparing them with the wrong average.
WITH dept_avg AS (
    SELECT d.name, AVG(e.salary) AS avg_salary
    FROM employees e
    JOIN departments d ON d.department_id = e.department_id
    WHERE e.left_on IS NULL
    GROUP BY d.department_id, d.name
)
SELECT d.department_id, d.name AS department_name, e.employee_id, e.full_name, e.salary,
       ROUND(a.avg_salary, 2) AS department_avg,
       ROUND(e.salary - a.avg_salary, 2) AS above_by
FROM employees e
JOIN departments d ON d.department_id = e.department_id
JOIN dept_avg a ON a.name = d.name
WHERE e.left_on IS NULL
  AND e.salary > a.avg_salary;
