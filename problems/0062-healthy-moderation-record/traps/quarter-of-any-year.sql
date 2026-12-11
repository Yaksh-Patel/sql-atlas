-- Picks the third quarter by quarter number alone, so a slow report from summer 2024 rules a healthy community out.
SELECT c.community_id,
       c.name,
       COUNT(*) AS reports,
       ROUND(100.0 * COUNT(*) FILTER (WHERE r.resolved_at <= r.reported_at + interval '24 hours')
                   / COUNT(*), 1) AS within_24h_pct
FROM communities AS c
JOIN reports AS r ON r.community_id = c.community_id
WHERE EXTRACT(QUARTER FROM r.reported_at) = 3
GROUP BY c.community_id, c.name
HAVING COUNT(*) >= 5
   AND COUNT(*) FILTER (WHERE r.resolved_at <= r.reported_at + interval '24 hours')
       >= 0.9 * COUNT(*)
   AND bool_and(COALESCE(r.resolved_at, timestamp '2025-10-02 00:00:00')
                <= r.reported_at + interval '72 hours')
ORDER BY within_24h_pct DESC, c.community_id;
