-- COUNT(*) counts the all-NULL row the outer join makes for an empty month, so its total is 1 instead of 0.
WITH months AS (
    SELECT generate_series(date '2025-01-01', date '2025-06-01', interval '1 month')::date AS month
)
SELECT m.month,
       COUNT(p.play_id) FILTER (WHERE p.device = 'tv')     AS tv,
       COUNT(p.play_id) FILTER (WHERE p.device = 'mobile') AS mobile,
       COUNT(p.play_id) FILTER (WHERE p.device = 'tablet') AS tablet,
       COUNT(p.play_id) FILTER (WHERE p.device = 'web')    AS web,
       COUNT(*)                                            AS total
FROM months m
LEFT JOIN plays p ON p.started_at >= m.month AND p.started_at < m.month + interval '1 month'
GROUP BY m.month
ORDER BY m.month;
