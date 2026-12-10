-- Expand each absence's 2025 days with generate_series, keep each person's distinct days, and find the spells as islands of consecutive dates (date minus ROW_NUMBER).
WITH days AS (
    SELECT DISTINCT a.employee_id, g.day::date AS day
    FROM absences AS a
    CROSS JOIN LATERAL generate_series(GREATEST(a.starts_on, DATE '2025-01-01'),
                                       LEAST(a.ends_on, DATE '2025-12-31'),
                                       INTERVAL '1 day') AS g(day)
),
keyed AS (
    SELECT employee_id, day,
           day - (ROW_NUMBER() OVER (PARTITION BY employee_id ORDER BY day))::int AS spell_key
    FROM days
),
spells AS (
    SELECT employee_id, COUNT(*) AS days
    FROM keyed
    GROUP BY employee_id, spell_key
)
SELECT employee_id, SUM(days) AS leave_days, COUNT(*) AS spells, MAX(days) AS longest_spell_days
FROM spells
GROUP BY employee_id
ORDER BY leave_days DESC, employee_id;
