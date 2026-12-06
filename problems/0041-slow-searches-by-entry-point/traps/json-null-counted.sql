-- Uses the ? operator (key exists) for timed searches, so "latencyMs": null counts as timed.
SELECT properties->>'source' AS source,
       COUNT(*) AS searches,
       COUNT(*) FILTER (WHERE properties ? 'latencyMs') AS timed_searches,
       COUNT(*) FILTER (WHERE (properties->>'latencyMs')::int >= 1000) AS slow_searches
FROM events
WHERE event_type = 'search'
GROUP BY properties->>'source';
