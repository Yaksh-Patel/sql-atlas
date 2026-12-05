-- The average is right (current staff only), but leavers paid above it are returned too.
WITH with_avg AS (
    SELECT employee_id, full_name, department_id, salary,
           AVG(salary) FILTER (WHERE left_on IS NULL) OVER (PARTITION BY department_id) AS dept_avg
    FROM employees
)
SELECT d.department_id, d.name AS department_name, w.employee_id, w.full_name, w.salary,
       ROUND(w.dept_avg, 2) AS department_avg,
       ROUND(w.salary - w.dept_avg, 2) AS above_by
FROM with_avg w
JOIN departments d ON d.department_id = w.department_id
WHERE w.salary > w.dept_avg;
