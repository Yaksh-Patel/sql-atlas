-- Divides by the new salary instead of the previous one, so every percentage comes out too small.
WITH changes AS (
    SELECT employee_id, effective_on, salary AS new_salary,
           LAG(salary) OVER (PARTITION BY employee_id ORDER BY effective_on) AS previous_salary
    FROM salary_history
),
ranked AS (
    SELECT *, (new_salary - previous_salary) * 100.0 / new_salary AS pct,
           ROW_NUMBER() OVER (PARTITION BY employee_id
                              ORDER BY (new_salary - previous_salary) * 100.0 / new_salary DESC, effective_on) AS rn
    FROM changes
    WHERE new_salary > previous_salary
)
SELECT employee_id, effective_on, previous_salary, new_salary, ROUND(pct, 2) AS rise_pct
FROM ranked
WHERE rn = 1;
