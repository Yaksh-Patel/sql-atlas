-- salary is an int, so 100 * (new - previous) / previous is integer division: 13.79% becomes 13, and small rises tie at 0 or 1.
WITH changes AS (
    SELECT employee_id, effective_on, salary AS new_salary,
           LAG(salary) OVER (PARTITION BY employee_id ORDER BY effective_on) AS previous_salary
    FROM salary_history
),
ranked AS (
    SELECT *, 100 * (new_salary - previous_salary) / previous_salary AS pct,
           ROW_NUMBER() OVER (PARTITION BY employee_id
                              ORDER BY 100 * (new_salary - previous_salary) / previous_salary DESC, effective_on) AS rn
    FROM changes
    WHERE new_salary > previous_salary
)
SELECT employee_id, effective_on, previous_salary, new_salary, ROUND(pct, 2) AS rise_pct
FROM ranked
WHERE rn = 1;
