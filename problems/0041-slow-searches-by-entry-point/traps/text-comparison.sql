-- Compares the ->> text with '1000' as text: '950' >= '1000' is true because '9' sorts after '1'.
SELECT properties->>'source' AS source,
       COUNT(*) AS searches,
       COUNT(properties->>'latencyMs') AS timed_searches,
       COUNT(*) FILTER (WHERE properties->>'latencyMs' >= '1000') AS slow_searches
FROM events
WHERE event_type = 'search'
GROUP BY properties->>'source';
