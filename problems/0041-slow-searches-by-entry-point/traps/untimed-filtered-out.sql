-- Filters to searches with a latency in WHERE, so untimed searches drop out of searches (and a source with none timed disappears).
SELECT properties->>'source' AS source,
       COUNT(*) AS searches,
       COUNT(properties->>'latencyMs') AS timed_searches,
       COUNT(*) FILTER (WHERE (properties->>'latencyMs')::int >= 1000) AS slow_searches
FROM events
WHERE event_type = 'search'
  AND properties->>'latencyMs' IS NOT NULL
GROUP BY properties->>'source';
