-- Counts the slow reports and takes them away from the total: an open report's resolved_at - reported_at is NULL, not > 24 hours, so it is counted as quick.
SELECT c.community_id,
       c.name,
       COUNT(*) AS reports,
       ROUND(100.0 * (COUNT(*) - COUNT(*) FILTER (WHERE r.resolved_at - r.reported_at > interval '24 hours'))
                   / COUNT(*), 1) AS within_24h_pct
FROM communities AS c
JOIN reports AS r ON r.community_id = c.community_id
WHERE r.reported_at >= '2025-07-01'
  AND r.reported_at <  '2025-10-01'
GROUP BY c.community_id, c.name
HAVING COUNT(*) >= 5
   AND COUNT(*) - COUNT(*) FILTER (WHERE r.resolved_at - r.reported_at > interval '24 hours')
       >= 0.9 * COUNT(*)
   AND bool_and(COALESCE(r.resolved_at, timestamp '2025-10-02 00:00:00')
                <= r.reported_at + interval '72 hours')
ORDER BY within_24h_pct DESC, c.community_id;
