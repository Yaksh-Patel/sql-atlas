-- Rounds the percentage before ranking, so two rises that only look equal after rounding go to the earlier one.
WITH changes AS (
    SELECT employee_id, effective_on,
           LAG(salary) OVER (PARTITION BY employee_id ORDER BY effective_on) AS previous_salary,
           salary AS new_salary
    FROM salary_history
),
rises AS (
    SELECT employee_id, effective_on, previous_salary, new_salary,
           ROUND((new_salary - previous_salary) * 100.0 / previous_salary, 2) AS pct
    FROM changes
    WHERE new_salary > previous_salary
),
ranked AS (
    SELECT *, ROW_NUMBER() OVER (PARTITION BY employee_id ORDER BY pct DESC, effective_on) AS rn
    FROM rises
)
SELECT employee_id, effective_on, previous_salary, new_salary, pct AS rise_pct
FROM ranked
WHERE rn = 1;
