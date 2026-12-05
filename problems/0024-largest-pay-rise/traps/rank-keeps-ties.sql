-- RANK() = 1 with no tie-breaker keeps every rise that shares the top percentage, instead of only the earliest.
WITH changes AS (
    SELECT employee_id, effective_on, salary AS new_salary,
           LAG(salary) OVER (PARTITION BY employee_id ORDER BY effective_on) AS previous_salary
    FROM salary_history
),
ranked AS (
    SELECT *, (new_salary - previous_salary) * 100.0 / previous_salary AS pct,
           RANK() OVER (PARTITION BY employee_id
                        ORDER BY (new_salary - previous_salary) * 100.0 / previous_salary DESC) AS rnk
    FROM changes
    WHERE new_salary > previous_salary
)
SELECT employee_id, effective_on, previous_salary, new_salary, ROUND(pct, 2) AS rise_pct
FROM ranked
WHERE rnk = 1;
