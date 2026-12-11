-- Finds searches by the presence of a source key, not by event_type.
SELECT properties->>'source' AS source, COUNT(*) AS searches, COUNT(properties->>'latencyMs') AS timed_searches, COUNT(*) FILTER (WHERE (properties->>'latencyMs')::int >= 1000) AS slow_searches
FROM events WHERE properties ? 'source' GROUP BY 1;
