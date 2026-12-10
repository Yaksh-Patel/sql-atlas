-- Uses RANK instead of DENSE_RANK: two days tied for the top both get 1 and the next count gets 3, so nothing is ranked 2.
SELECT MAX(active_users) AS runner_up_dau
FROM (
    SELECT active_users,
           RANK() OVER (ORDER BY active_users DESC) AS pos
    FROM daily_actives
    WHERE active_users IS NOT NULL
) ranked
WHERE pos = 2;
