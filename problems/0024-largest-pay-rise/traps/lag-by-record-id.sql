-- LAG is ordered by record_id, which follows load order, not effective_on: back-filled records are compared with the wrong neighbours.
WITH changes AS (
    SELECT employee_id, effective_on, salary AS new_salary,
           LAG(salary) OVER (PARTITION BY employee_id ORDER BY record_id) AS previous_salary
    FROM salary_history
),
ranked AS (
    SELECT *, (new_salary - previous_salary) * 100.0 / previous_salary AS pct,
           ROW_NUMBER() OVER (PARTITION BY employee_id
                              ORDER BY (new_salary - previous_salary) * 100.0 / previous_salary DESC, effective_on) AS rn
    FROM changes
    WHERE new_salary > previous_salary
)
SELECT employee_id, effective_on, previous_salary, new_salary, ROUND(pct, 2) AS rise_pct
FROM ranked
WHERE rn = 1;
