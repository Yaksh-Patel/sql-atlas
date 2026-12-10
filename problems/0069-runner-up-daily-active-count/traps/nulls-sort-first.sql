-- Distinct counts sorted descending with OFFSET 1 but NULL days left in: Postgres sorts NULL first in a descending sort, so the "second" value is the top count.
SELECT (SELECT DISTINCT active_users
        FROM daily_actives
        ORDER BY active_users DESC
        LIMIT 1 OFFSET 1) AS runner_up_dau;
