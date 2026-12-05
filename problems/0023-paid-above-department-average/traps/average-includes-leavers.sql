-- Only current staff are returned, but the department average still includes leavers' salaries.
SELECT d.department_id, d.name AS department_name, s.employee_id, s.full_name, s.salary,
       ROUND(s.dept_avg, 2) AS department_avg,
       ROUND(s.salary - s.dept_avg, 2) AS above_by
FROM (
    SELECT e.employee_id, e.full_name, e.department_id, e.salary,
           (SELECT AVG(e2.salary)
            FROM employees e2
            WHERE e2.department_id = e.department_id) AS dept_avg
    FROM employees e
    WHERE e.left_on IS NULL
) s
JOIN departments d ON d.department_id = s.department_id
WHERE s.salary > s.dept_avg;
