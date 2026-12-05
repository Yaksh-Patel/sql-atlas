-- SUM over a CASE with no ELSE adds up nothing but NULLs when a device has no plays that month, and returns NULL instead of 0.
WITH months AS (
    SELECT generate_series(date '2025-01-01', date '2025-06-01', interval '1 month')::date AS month
)
SELECT m.month,
       SUM(CASE WHEN p.device = 'tv'     THEN 1 END) AS tv,
       SUM(CASE WHEN p.device = 'mobile' THEN 1 END) AS mobile,
       SUM(CASE WHEN p.device = 'tablet' THEN 1 END) AS tablet,
       SUM(CASE WHEN p.device = 'web'    THEN 1 END) AS web,
       COUNT(p.play_id) AS total
FROM months m
LEFT JOIN plays p ON p.started_at >= m.month AND p.started_at < m.month + interval '1 month'
GROUP BY m.month
ORDER BY m.month;
