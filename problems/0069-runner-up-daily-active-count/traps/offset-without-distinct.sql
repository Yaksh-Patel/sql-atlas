-- LIMIT 1 OFFSET 1 over the rows, not the distinct values: when the top count happens on two days, the "second" row is the top count again.
SELECT (SELECT active_users
        FROM daily_actives
        WHERE active_users IS NOT NULL
        ORDER BY active_users DESC
        LIMIT 1 OFFSET 1) AS runner_up_dau;
