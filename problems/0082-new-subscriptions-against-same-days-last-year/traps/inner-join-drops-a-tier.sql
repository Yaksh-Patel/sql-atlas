-- Counts each window per plan separately and joins the two with an inner JOIN, so a tier with no subscriptions in either window disappears.
WITH cutoff AS (
    SELECT MAX(started_at)::date AS cut_day FROM subscriptions
),
this_year AS (
    SELECT s.plan, COUNT(*) AS this_year_subs
    FROM subscriptions s CROSS JOIN cutoff c
    WHERE s.started_at >= date_trunc('year', c.cut_day)::date AND s.started_at < c.cut_day + 1
    GROUP BY s.plan
),
last_year AS (
    SELECT s.plan, COUNT(*) AS last_year_subs
    FROM subscriptions s CROSS JOIN cutoff c
    WHERE s.started_at >= (date_trunc('year', c.cut_day) - interval '1 year')::date
      AND s.started_at < (c.cut_day - interval '1 year')::date + 1
    GROUP BY s.plan
)
SELECT p.plan, l.last_year_subs, t.this_year_subs,
       ROUND(100.0 * (t.this_year_subs - l.last_year_subs) / NULLIF(l.last_year_subs, 0), 1) AS growth_pct
FROM plans p
JOIN last_year l ON l.plan = p.plan
JOIN this_year t ON t.plan = p.plan
ORDER BY p.screen_limit, p.plan;
