-- Uses >= instead of >, so someone paid exactly the average (such as the only person in a department) is returned.
WITH current_staff AS (
    SELECT employee_id, full_name, department_id, salary,
           AVG(salary) OVER (PARTITION BY department_id) AS dept_avg
    FROM employees
    WHERE left_on IS NULL AND department_id IS NOT NULL
)
SELECT d.department_id, d.name AS department_name, c.employee_id, c.full_name, c.salary,
       ROUND(c.dept_avg, 2) AS department_avg,
       ROUND(c.salary - c.dept_avg, 2) AS above_by
FROM current_staff c
JOIN departments d ON d.department_id = c.department_id
WHERE c.salary >= c.dept_avg;
