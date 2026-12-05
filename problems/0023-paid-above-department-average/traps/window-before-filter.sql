-- The window average is taken over every row, leavers included; leavers are only filtered out afterwards.
WITH with_avg AS (
    SELECT employee_id, full_name, department_id, salary, left_on,
           AVG(salary) OVER (PARTITION BY department_id) AS dept_avg
    FROM employees
)
SELECT d.department_id, d.name AS department_name, w.employee_id, w.full_name, w.salary,
       ROUND(w.dept_avg, 2) AS department_avg,
       ROUND(w.salary - w.dept_avg, 2) AS above_by
FROM with_avg w
JOIN departments d ON d.department_id = w.department_id
WHERE w.left_on IS NULL
  AND w.salary > w.dept_avg;
