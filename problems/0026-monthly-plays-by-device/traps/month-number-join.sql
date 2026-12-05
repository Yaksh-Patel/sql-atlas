-- Matches plays to months by month number alone, so January 2024 plays land in January 2025.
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
LEFT JOIN plays p ON EXTRACT(MONTH FROM p.started_at) = EXTRACT(MONTH FROM m.month)
GROUP BY m.month
ORDER BY m.month;
