-- Filters DENSE_RANK = 2 and returns those rows: right when a runner-up exists, but no row at all when it doesn't.
SELECT DISTINCT active_users AS runner_up_dau
FROM (
    SELECT active_users,
           DENSE_RANK() OVER (ORDER BY active_users DESC) AS pos
    FROM daily_actives
    WHERE active_users IS NOT NULL
) ranked
WHERE pos = 2;
