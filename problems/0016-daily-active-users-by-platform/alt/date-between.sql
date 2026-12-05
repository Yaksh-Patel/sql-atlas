-- Filter on the date rather than the timestamp: BETWEEN is inclusive at both ends, which is right for dates.
SELECT occurred_at::date AS activity_date, platform, COUNT(DISTINCT user_id) AS active_users
FROM events
WHERE occurred_at::date BETWEEN DATE '2024-06-10' AND DATE '2024-06-16'
GROUP BY 1, 2
ORDER BY 1, 2;
