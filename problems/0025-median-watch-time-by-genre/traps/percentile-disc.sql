-- PERCENTILE_DISC returns an actual value from the list instead of interpolating, so an even number of plays gives the lower middle value.
SELECT t.genre,
       COUNT(*) AS plays,
       ROUND(PERCENTILE_DISC(0.5) WITHIN GROUP (ORDER BY p.seconds_watched) / 60.0, 2) AS median_minutes,
       ROUND(PERCENTILE_DISC(0.9) WITHIN GROUP (ORDER BY p.seconds_watched) / 60.0, 2) AS p90_minutes
FROM plays p
JOIN titles t ON t.title_id = p.title_id
WHERE p.seconds_watched IS NOT NULL
GROUP BY t.genre;
