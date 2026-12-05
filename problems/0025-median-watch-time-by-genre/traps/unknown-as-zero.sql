-- Treats an unknown duration as 0 seconds, which counts those plays and drags both percentiles down.
SELECT t.genre,
       COUNT(*) AS plays,
       ROUND((PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY COALESCE(p.seconds_watched, 0)) / 60)::numeric, 2) AS median_minutes,
       ROUND((PERCENTILE_CONT(0.9) WITHIN GROUP (ORDER BY COALESCE(p.seconds_watched, 0)) / 60)::numeric, 2) AS p90_minutes
FROM plays p
JOIN titles t ON t.title_id = p.title_id
GROUP BY t.genre;
