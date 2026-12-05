-- No window functions: a correlated subquery finds the previous salary, then the best rise is matched on MAX percentage and the earliest date.
WITH rises AS (
    SELECT s.employee_id, s.effective_on, p.previous_salary, s.salary AS new_salary,
           (s.salary - p.previous_salary) * 100.0 / p.previous_salary AS pct
    FROM salary_history s
    JOIN LATERAL (
        SELECT prev.salary AS previous_salary
        FROM salary_history prev
        WHERE prev.employee_id = s.employee_id
          AND prev.effective_on < s.effective_on
        ORDER BY prev.effective_on DESC
        LIMIT 1
    ) p ON true
    WHERE s.salary > p.previous_salary
),
best AS (
    SELECT employee_id, MAX(pct) AS pct FROM rises GROUP BY employee_id
),
first_best AS (
    SELECT r.employee_id, MIN(r.effective_on) AS effective_on
    FROM rises r
    JOIN best b ON b.employee_id = r.employee_id AND b.pct = r.pct
    GROUP BY r.employee_id
)
SELECT r.employee_id, r.effective_on, r.previous_salary, r.new_salary, ROUND(r.pct, 2) AS rise_pct
FROM rises r
JOIN first_best f ON f.employee_id = r.employee_id AND f.effective_on = r.effective_on;
