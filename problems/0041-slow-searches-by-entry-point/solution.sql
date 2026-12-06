SELECT properties->>'source' AS source,
       COUNT(*) AS searches,
       COUNT(properties->>'latencyMs') AS timed_searches,
       COUNT(*) FILTER (WHERE (properties->>'latencyMs')::int >= 1000) AS slow_searches
FROM events
WHERE event_type = 'search'
GROUP BY properties->>'source';
