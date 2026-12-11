-- De-duplicates identical (viewer, title, seconds) plays first, so a repeat play of exactly the same length counts once.
SELECT t.genre, COUNT(*) AS plays,
       ROUND((PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY p.seconds_watched) / 60)::numeric, 2) AS median_minutes,
       ROUND((PERCENTILE_CONT(0.9) WITHIN GROUP (ORDER BY p.seconds_watched) / 60)::numeric, 2) AS p90_minutes
FROM (SELECT DISTINCT viewer_id, title_id, seconds_watched FROM plays) p JOIN titles t ON t.title_id = p.title_id
WHERE p.seconds_watched IS NOT NULL
GROUP BY t.genre ;
