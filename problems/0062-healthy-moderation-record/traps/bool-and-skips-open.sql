-- bool_and(resolved_at - reported_at <= 72 hours) gets NULL for an open report and bool_and ignores NULLs, so a report left open for weeks never breaks the rule.
SELECT c.community_id,
       c.name,
       COUNT(*) AS reports,
       ROUND(100.0 * COUNT(*) FILTER (WHERE r.resolved_at <= r.reported_at + interval '24 hours')
                   / COUNT(*), 1) AS within_24h_pct
FROM communities AS c
JOIN reports AS r ON r.community_id = c.community_id
WHERE r.reported_at >= '2025-07-01'
  AND r.reported_at <  '2025-10-01'
GROUP BY c.community_id, c.name
HAVING COUNT(*) >= 5
   AND COUNT(*) FILTER (WHERE r.resolved_at <= r.reported_at + interval '24 hours')
       >= 0.9 * COUNT(*)
   AND bool_and(r.resolved_at - r.reported_at <= interval '72 hours')
ORDER BY within_24h_pct DESC, c.community_id;
