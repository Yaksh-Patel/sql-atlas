-- Compares with -> (jsonb) instead of ->> plus a cast: right for JSON numbers, but a latency stored as a JSON string ("1450") sorts below every number, so it is never slow.
SELECT properties->>'source' AS source,
       COUNT(*) AS searches,
       COUNT(properties->>'latencyMs') AS timed_searches,
       COUNT(*) FILTER (WHERE properties->'latencyMs' >= '1000') AS slow_searches
FROM events
WHERE event_type = 'search'
GROUP BY properties->>'source';
