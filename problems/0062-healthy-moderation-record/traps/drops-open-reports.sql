-- WHERE resolved_at IS NOT NULL throws away open reports: they stop counting against the 24-hour share and the 72-hour rule, and the report count shrinks.
SELECT c.community_id,
       c.name,
       COUNT(*) AS reports,
       ROUND(100.0 * COUNT(*) FILTER (WHERE r.resolved_at <= r.reported_at + interval '24 hours')
                   / COUNT(*), 1) AS within_24h_pct
FROM communities AS c
JOIN reports AS r ON r.community_id = c.community_id
WHERE r.reported_at >= '2025-07-01'
  AND r.reported_at <  '2025-10-01'
  AND r.resolved_at IS NOT NULL
GROUP BY c.community_id, c.name
HAVING COUNT(*) >= 5
   AND COUNT(*) FILTER (WHERE r.resolved_at <= r.reported_at + interval '24 hours')
       >= 0.9 * COUNT(*)
   AND bool_and(r.resolved_at <= r.reported_at + interval '72 hours')
ORDER BY within_24h_pct DESC, c.community_id;
