-- Reads joins and leaves off the change in the total: on a day when one user joins and another leaves, both vanish.
WITH active_days AS (
    SELECT DISTINCT user_id, occurred_at::date AS active_on
    FROM events
),
calendar AS (
    SELECT generate_series(date '2025-04-30', date '2025-05-31', interval '1 day')::date AS day
),
totals AS (
    SELECT c.day, COUNT(DISTINCT a.user_id) AS active_base
    FROM calendar AS c
    LEFT JOIN active_days AS a ON a.active_on BETWEEN c.day - 27 AND c.day
    GROUP BY c.day
),
changes AS (
    SELECT day, active_base, active_base - LAG(active_base) OVER (ORDER BY day) AS change
    FROM totals
)
SELECT day, active_base, GREATEST(change, 0) AS joined_base, GREATEST(-change, 0) AS left_base
FROM changes
WHERE day >= date '2025-05-01'
ORDER BY day;
