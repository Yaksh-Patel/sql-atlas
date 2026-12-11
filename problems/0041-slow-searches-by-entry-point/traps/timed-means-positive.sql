-- Treats only a latency above 0 as timed: a 0 ms search counts as untimed.
SELECT properties->>'source' AS source, COUNT(*) AS searches, COUNT(*) FILTER (WHERE (properties->>'latencyMs')::int > 0) AS timed_searches, COUNT(*) FILTER (WHERE (properties->>'latencyMs')::int >= 1000) AS slow_searches
FROM events WHERE event_type = 'search' GROUP BY 1;
