-- SUM(CASE …) counts the quick reports, and the 72-hour rule is a NOT EXISTS looking for any quarter report in the community that waited too long.
SELECT c.community_id,
       c.name,
       COUNT(*) AS reports,
       ROUND(100.0 * SUM(CASE WHEN r.resolved_at - r.reported_at <= interval '24 hours' THEN 1 ELSE 0 END)
                   / COUNT(*), 1) AS within_24h_pct
FROM communities AS c
JOIN reports AS r ON r.community_id = c.community_id
WHERE r.reported_at >= '2025-07-01'
  AND r.reported_at <  '2025-10-01'
GROUP BY c.community_id, c.name
HAVING COUNT(*) >= 5
   AND 10 * SUM(CASE WHEN r.resolved_at - r.reported_at <= interval '24 hours' THEN 1 ELSE 0 END)
       >= 9 * COUNT(*)
   AND NOT EXISTS (
        SELECT 1
        FROM reports AS slow
        WHERE slow.community_id = c.community_id
          AND slow.reported_at >= '2025-07-01'
          AND slow.reported_at <  '2025-10-01'
          AND (slow.resolved_at > slow.reported_at + interval '72 hours'
               OR (slow.resolved_at IS NULL
                   AND timestamp '2025-10-02 00:00:00' > slow.reported_at + interval '72 hours')))
ORDER BY within_24h_pct DESC, c.community_id;
