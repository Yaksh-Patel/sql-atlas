-- Uses the latest started_at itself (a timestamp) as the cut-off and subtracts a year, so last year's window stops at that time of day instead of the end of the day.
WITH cutoff AS (
    SELECT MAX(started_at) AS cut_at FROM subscriptions
),
counts AS (
    SELECT p.plan, p.screen_limit,
           COUNT(s.subscription_id) FILTER (
               WHERE s.started_at >= date_trunc('year', c.cut_at) - interval '1 year'
                 AND s.started_at <= c.cut_at - interval '1 year') AS last_year_subs,
           COUNT(s.subscription_id) FILTER (
               WHERE s.started_at >= date_trunc('year', c.cut_at)
                 AND s.started_at <= c.cut_at) AS this_year_subs
    FROM plans p
    CROSS JOIN cutoff c
    LEFT JOIN subscriptions s ON s.plan = p.plan
    GROUP BY p.plan, p.screen_limit
)
SELECT plan, last_year_subs, this_year_subs,
       ROUND(100.0 * (this_year_subs - last_year_subs) / NULLIF(last_year_subs, 0), 1) AS growth_pct
FROM counts
ORDER BY screen_limit, plan;
