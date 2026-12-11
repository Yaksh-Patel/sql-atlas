-- Tests timed as COALESCE(latency, 0) > 0: a real latency of 0 ms looks untimed.
SELECT properties->>'source' AS source, COUNT(*) AS searches, COUNT(*) FILTER (WHERE COALESCE((properties->>'latencyMs')::int, 0) > 0) AS timed_searches, COUNT(*) FILTER (WHERE (properties->>'latencyMs')::int >= 1000) AS slow_searches FROM events WHERE event_type = 'search' GROUP BY 1;
