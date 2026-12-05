-- Groups the plays themselves by month, so a month with no plays at all has no row.
SELECT date_trunc('month', started_at)::date AS month,
       COUNT(*) FILTER (WHERE device = 'tv')     AS tv,
       COUNT(*) FILTER (WHERE device = 'mobile') AS mobile,
       COUNT(*) FILTER (WHERE device = 'tablet') AS tablet,
       COUNT(*) FILTER (WHERE device = 'web')    AS web,
       COUNT(*)                                  AS total
FROM plays
WHERE started_at >= '2025-01-01' AND started_at < '2025-07-01'
GROUP BY 1
ORDER BY 1;
