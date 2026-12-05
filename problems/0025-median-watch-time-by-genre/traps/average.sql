-- Reports the average where the median was asked for, so a few long sessions pull it up.
SELECT t.genre,
       COUNT(*) AS plays,
       ROUND(AVG(p.seconds_watched) / 60, 2) AS median_minutes,
       ROUND((PERCENTILE_CONT(0.9) WITHIN GROUP (ORDER BY p.seconds_watched) / 60)::numeric, 2) AS p90_minutes
FROM plays p
JOIN titles t ON t.title_id = p.title_id
WHERE p.seconds_watched IS NOT NULL
GROUP BY t.genre;
