-- Counts the active dates inside the window instead of the different users, so someone active on five days counts five times.
WITH active_days AS (
    SELECT DISTINCT user_id, occurred_at::date AS active_on
    FROM events
),
calendar AS (
    SELECT generate_series(date '2025-05-01', date '2025-05-31', interval '1 day')::date AS day
),
base AS (
    SELECT c.day, COUNT(a.user_id) AS active_base
    FROM calendar AS c
    LEFT JOIN active_days AS a ON a.active_on BETWEEN c.day - 27 AND c.day
    GROUP BY c.day
),
neighbours AS (
    SELECT active_on,
           active_on - LAG(active_on) OVER (PARTITION BY user_id ORDER BY active_on) AS since_prev,
           LEAD(active_on) OVER (PARTITION BY user_id ORDER BY active_on) - active_on AS until_next
    FROM active_days
)
SELECT b.day, b.active_base,
       (SELECT COUNT(*) FROM neighbours AS n
        WHERE n.active_on = b.day AND COALESCE(n.since_prev, 99) > 28) AS joined_base,
       (SELECT COUNT(*) FROM neighbours AS n
        WHERE n.active_on + 28 = b.day AND COALESCE(n.until_next, 99) > 28) AS left_base
FROM base AS b
ORDER BY b.day;
