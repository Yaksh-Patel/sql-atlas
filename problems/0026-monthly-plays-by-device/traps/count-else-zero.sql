-- COUNT counts every non-NULL value, and ELSE 0 is not NULL, so every device column counts every play.
WITH months AS (
    SELECT generate_series(date '2025-01-01', date '2025-06-01', interval '1 month')::date AS month
)
SELECT m.month,
       COUNT(CASE WHEN p.device = 'tv'     THEN 1 ELSE 0 END) AS tv,
       COUNT(CASE WHEN p.device = 'mobile' THEN 1 ELSE 0 END) AS mobile,
       COUNT(CASE WHEN p.device = 'tablet' THEN 1 ELSE 0 END) AS tablet,
       COUNT(CASE WHEN p.device = 'web'    THEN 1 ELSE 0 END) AS web,
       COUNT(p.play_id) AS total
FROM months m
LEFT JOIN plays p ON p.started_at >= m.month AND p.started_at < m.month + interval '1 month'
GROUP BY m.month
ORDER BY m.month;
