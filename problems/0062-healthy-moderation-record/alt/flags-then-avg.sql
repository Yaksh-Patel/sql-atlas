-- Works out each quarter report's flags once in a CTE (quick as 1 or 0, and its wait as an interval), then decides with AVG and MAX in HAVING.
WITH q3 AS (
    SELECT community_id,
           CASE WHEN resolved_at IS NOT NULL
                 AND resolved_at - reported_at <= interval '24 hours' THEN 1 ELSE 0 END AS quick,
           COALESCE(resolved_at, timestamp '2025-10-02 00:00:00') - reported_at AS wait
    FROM reports
    WHERE reported_at >= '2025-07-01'
      AND reported_at <  '2025-10-01'
)
SELECT c.community_id,
       c.name,
       COUNT(*)                   AS reports,
       ROUND(100 * AVG(q.quick), 1) AS within_24h_pct
FROM q3 AS q
JOIN communities AS c ON c.community_id = q.community_id
GROUP BY c.community_id, c.name
HAVING COUNT(*) >= 5
   AND AVG(q.quick) >= 0.9
   AND MAX(q.wait) <= interval '72 hours'
ORDER BY within_24h_pct DESC, c.community_id;
