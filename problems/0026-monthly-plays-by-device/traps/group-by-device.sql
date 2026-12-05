-- Groups by device as well as month, so each month comes back as several rows with one device filled in on each.
WITH months AS (
    SELECT generate_series(date '2025-01-01', date '2025-06-01', interval '1 month')::date AS month
)
SELECT m.month,
       COUNT(p.play_id) FILTER (WHERE p.device = 'tv')     AS tv,
       COUNT(p.play_id) FILTER (WHERE p.device = 'mobile') AS mobile,
       COUNT(p.play_id) FILTER (WHERE p.device = 'tablet') AS tablet,
       COUNT(p.play_id) FILTER (WHERE p.device = 'web')    AS web,
       COUNT(p.play_id)                                    AS total
FROM months m
LEFT JOIN plays p ON p.started_at >= m.month AND p.started_at < m.month + interval '1 month'
GROUP BY m.month, p.device
ORDER BY m.month;
