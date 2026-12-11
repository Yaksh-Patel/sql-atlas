-- Orders by the exact share instead of the rounded percentage returned, so two communities that both show 90.9 come out by share, not by community_id.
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
   AND bool_and(COALESCE(r.resolved_at, timestamp '2025-10-02 00:00:00')
                <= r.reported_at + interval '72 hours')
ORDER BY 1.0 * COUNT(*) FILTER (WHERE r.resolved_at <= r.reported_at + interval '24 hours')
         / COUNT(*) DESC,
         c.community_id;
