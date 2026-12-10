-- Takes the second of the distinct counts with LIMIT 1 OFFSET 1, skipping NULL days, inside a scalar subquery so an answer that doesn't exist comes back as a NULL row.
SELECT (SELECT DISTINCT active_users
        FROM daily_actives
        WHERE active_users IS NOT NULL
        ORDER BY active_users DESC
        LIMIT 1 OFFSET 1) AS runner_up_dau;
