-- Distinct values with LIMIT 1 OFFSET 1 as the whole query: when there is no second value, the result has no rows instead of one NULL row.
SELECT DISTINCT active_users AS runner_up_dau
FROM daily_actives
WHERE active_users IS NOT NULL
ORDER BY active_users DESC
LIMIT 1 OFFSET 1;
