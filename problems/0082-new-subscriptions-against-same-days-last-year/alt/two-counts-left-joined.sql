-- Count each window per plan in its own CTE (comparing started_at::date with BETWEEN), then LEFT JOIN both onto plans and COALESCE the missing counts to 0.
WITH cutoff AS (
    SELECT MAX(started_at)::date AS cut_day,
           (MAX(started_at) - interval '1 year')::date AS last_cut_day
    FROM subscriptions
),
this_year AS (
    SELECT s.plan, COUNT(*) AS n
    FROM subscriptions s CROSS JOIN cutoff c
    WHERE s.started_at::date BETWEEN make_date(EXTRACT(YEAR FROM c.cut_day)::int, 1, 1) AND c.cut_day
    GROUP BY s.plan
),
last_year AS (
    SELECT s.plan, COUNT(*) AS n
    FROM subscriptions s CROSS JOIN cutoff c
    WHERE s.started_at::date BETWEEN make_date(EXTRACT(YEAR FROM c.last_cut_day)::int, 1, 1) AND c.last_cut_day
    GROUP BY s.plan
)
SELECT p.plan,
       COALESCE(l.n, 0) AS last_year_subs,
       COALESCE(t.n, 0) AS this_year_subs,
       ROUND(100.0 * (COALESCE(t.n, 0) - l.n) / l.n, 1) AS growth_pct
FROM plans p
LEFT JOIN last_year l ON l.plan = p.plan
LEFT JOIN this_year t ON t.plan = p.plan
ORDER BY p.screen_limit, p.plan;
