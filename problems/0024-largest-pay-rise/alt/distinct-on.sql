-- DISTINCT ON keeps the first row per employee in the ORDER BY: highest percentage, then earliest date.
SELECT DISTINCT ON (employee_id)
       employee_id, effective_on, previous_salary, new_salary,
       ROUND((new_salary - previous_salary) * 100.0 / previous_salary, 2) AS rise_pct
FROM (
    SELECT employee_id, effective_on, salary AS new_salary,
           LAG(salary) OVER (PARTITION BY employee_id ORDER BY effective_on) AS previous_salary
    FROM salary_history
) c
WHERE new_salary > previous_salary
ORDER BY employee_id,
         (new_salary - previous_salary) * 100.0 / previous_salary DESC,
         effective_on;
