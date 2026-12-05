-- Counts the plays per month with SUM(CASE …) first, then left-joins the counts onto the six months and fills the gaps with COALESCE.
WITH counts AS (
    SELECT date_trunc('month', started_at)::date AS month,
           SUM(CASE WHEN device = 'tv'     THEN 1 ELSE 0 END) AS tv,
           SUM(CASE WHEN device = 'mobile' THEN 1 ELSE 0 END) AS mobile,
           SUM(CASE WHEN device = 'tablet' THEN 1 ELSE 0 END) AS tablet,
           SUM(CASE WHEN device = 'web'    THEN 1 ELSE 0 END) AS web,
           COUNT(*) AS total
    FROM plays
    WHERE started_at >= '2025-01-01' AND started_at < '2025-07-01'
    GROUP BY 1
)
SELECT m.month::date AS month,
       COALESCE(c.tv, 0)     AS tv,
       COALESCE(c.mobile, 0) AS mobile,
       COALESCE(c.tablet, 0) AS tablet,
       COALESCE(c.web, 0)    AS web,
       COALESCE(c.total, 0)  AS total
FROM generate_series(timestamp '2025-01-01', timestamp '2025-06-01', interval '1 month') AS m (month)
LEFT JOIN counts c ON c.month = m.month::date
ORDER BY 1;
