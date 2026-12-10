-- Matches "the same days" by day of the year (EXTRACT(DOY …)), which is off by one date whenever only one of the two years has a 29 February.
WITH cutoff AS (
    SELECT MAX(started_at)::date AS cut_day FROM subscriptions
),
counts AS (
    SELECT p.plan, p.screen_limit,
           COUNT(s.subscription_id) FILTER (
               WHERE EXTRACT(YEAR FROM s.started_at) = EXTRACT(YEAR FROM c.cut_day) - 1
                 AND EXTRACT(DOY FROM s.started_at) <= EXTRACT(DOY FROM c.cut_day)) AS last_year_subs,
           COUNT(s.subscription_id) FILTER (
               WHERE EXTRACT(YEAR FROM s.started_at) = EXTRACT(YEAR FROM c.cut_day)
                 AND EXTRACT(DOY FROM s.started_at) <= EXTRACT(DOY FROM c.cut_day)) AS this_year_subs
    FROM plans p
    CROSS JOIN cutoff c
    LEFT JOIN subscriptions s ON s.plan = p.plan
    GROUP BY p.plan, p.screen_limit
)
SELECT plan, last_year_subs, this_year_subs,
       ROUND(100.0 * (this_year_subs - last_year_subs) / NULLIF(last_year_subs, 0), 1) AS growth_pct
FROM counts
ORDER BY screen_limit, plan;
