-- Pull the two fields out once into typed columns in a CTE, then aggregate plain columns.
WITH searches AS (
    SELECT properties->>'source'               AS source,
           (properties->>'latencyMs')::numeric AS latency_ms
    FROM events
    WHERE event_type = 'search'
)
SELECT source,
       COUNT(*)                                   AS searches,
       COUNT(latency_ms)                          AS timed_searches,
       COUNT(*) FILTER (WHERE latency_ms >= 1000) AS slow_searches
FROM searches
GROUP BY source;
