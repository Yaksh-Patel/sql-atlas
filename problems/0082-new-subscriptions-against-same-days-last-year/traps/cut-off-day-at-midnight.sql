-- Compares the timestamps with BETWEEN … AND the cut-off date, which means midnight at the start of that day, so almost everything on the last day of each window is missed.
WITH cutoff AS (
    SELECT MAX(started_at)::date AS cut_day FROM subscriptions
),
counts AS (
    SELECT p.plan, p.screen_limit,
           COUNT(s.subscription_id) FILTER (
               WHERE s.started_at BETWEEN date_trunc('year', c.cut_day) - interval '1 year'
                                      AND c.cut_day - interval '1 year') AS last_year_subs,
           COUNT(s.subscription_id) FILTER (
               WHERE s.started_at BETWEEN date_trunc('year', c.cut_day) AND c.cut_day) AS this_year_subs
    FROM plans p
    CROSS JOIN cutoff c
    LEFT JOIN subscriptions s ON s.plan = p.plan
    GROUP BY p.plan, p.screen_limit
)
SELECT plan, last_year_subs, this_year_subs,
       ROUND(100.0 * (this_year_subs - last_year_subs) / NULLIF(last_year_subs, 0), 1) AS growth_pct
FROM counts
ORDER BY screen_limit, plan;
