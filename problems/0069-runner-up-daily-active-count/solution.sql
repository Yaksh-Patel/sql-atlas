SELECT MAX(active_users) AS runner_up_dau
FROM daily_actives
WHERE active_users < (SELECT MAX(active_users) FROM daily_actives);
