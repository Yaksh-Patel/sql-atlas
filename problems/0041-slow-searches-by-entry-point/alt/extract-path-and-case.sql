-- jsonb_extract_path_text is the function form of ->>; SUM(CASE …) counts the timed and the slow searches.
SELECT jsonb_extract_path_text(properties, 'source') AS source,
       COUNT(*) AS searches,
       SUM(CASE WHEN jsonb_extract_path_text(properties, 'latencyMs') IS NOT NULL THEN 1 ELSE 0 END) AS timed_searches,
       SUM(CASE WHEN jsonb_extract_path_text(properties, 'latencyMs')::numeric >= 1000 THEN 1 ELSE 0 END) AS slow_searches
FROM events
WHERE event_type = 'search'
GROUP BY 1;
