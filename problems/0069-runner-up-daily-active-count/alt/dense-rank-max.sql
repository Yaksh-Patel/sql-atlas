-- Ranks the counts with DENSE_RANK (NULL days left out) and takes MAX over the rows ranked 2: an aggregate with no GROUP BY always returns one row, NULL when nothing is ranked 2.
SELECT MAX(active_users) AS runner_up_dau
FROM (
    SELECT active_users,
           DENSE_RANK() OVER (ORDER BY active_users DESC) AS pos
    FROM daily_actives
    WHERE active_users IS NOT NULL
) ranked
WHERE pos = 2;
