-- Relies on PERCENTILE_CONT skipping NULLs but never filters them out, so COUNT(*) counts plays of unknown length and a genre with only unknown plays still appears.
SELECT t.genre,
       COUNT(*) AS plays,
       ROUND((PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY p.seconds_watched) / 60)::numeric, 2) AS median_minutes,
       ROUND((PERCENTILE_CONT(0.9) WITHIN GROUP (ORDER BY p.seconds_watched) / 60)::numeric, 2) AS p90_minutes
FROM plays p
JOIN titles t ON t.title_id = p.title_id
GROUP BY t.genre;
