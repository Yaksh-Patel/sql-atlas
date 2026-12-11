-- Breaks screen_limit ties by plan from Z to A instead of A to Z, so of two 2-screen plans the wrong one comes first.
WITH cutoff AS (
    -- The latest day in the data, as a date.
    SELECT MAX(started_at)::date AS cut_day
    FROM subscriptions
),
windows AS (
    -- Half-open ranges [from, to): "to" is midnight after each window's last day.
    SELECT date_trunc('year', cut_day)::date                       AS this_from,
           cut_day + 1                                             AS this_to,
           (date_trunc('year', cut_day) - interval '1 year')::date AS last_from,
           (cut_day - interval '1 year')::date + 1                 AS last_to  -- 29 Feb minus a year is 28 Feb
    FROM cutoff
),
counts AS (
    -- Every plan gets a row; COUNT(s.subscription_id) is 0 when nothing matches.
    SELECT p.plan, p.screen_limit,
           COUNT(s.subscription_id) FILTER (WHERE s.started_at >= w.last_from AND s.started_at < w.last_to) AS last_year_subs,
           COUNT(s.subscription_id) FILTER (WHERE s.started_at >= w.this_from AND s.started_at < w.this_to) AS this_year_subs
    FROM plans p
    CROSS JOIN windows w
    LEFT JOIN subscriptions s ON s.plan = p.plan
    GROUP BY p.plan, p.screen_limit
)
SELECT plan,
       last_year_subs,
       this_year_subs,
       ROUND(100.0 * (this_year_subs - last_year_subs) / NULLIF(last_year_subs, 0), 1) AS growth_pct
FROM counts
ORDER BY screen_limit, plan DESC;
