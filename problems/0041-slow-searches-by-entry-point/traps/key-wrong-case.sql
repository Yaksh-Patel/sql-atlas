-- Asks for 'latencyms': keys are case-sensitive, so ->> finds nothing and every search looks untimed.
SELECT properties->>'source' AS source,
       COUNT(*) AS searches,
       COUNT(properties->>'latencyms') AS timed_searches,
       COUNT(*) FILTER (WHERE (properties->>'latencyms')::int >= 1000) AS slow_searches
FROM events
WHERE event_type = 'search'
GROUP BY properties->>'source';
