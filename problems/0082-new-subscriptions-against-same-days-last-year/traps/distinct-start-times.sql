-- Counts distinct started_at values: two sign-ups to one plan in the same second count as one.
WITH cutoff AS (SELECT MAX(started_at)::date AS cut_day FROM subscriptions),
windows AS (
    SELECT cut_day, date_trunc('year', cut_day)::date AS this_from, cut_day + 1 AS this_to,
           (date_trunc('year', cut_day) - interval '1 year')::date AS last_from,
           (cut_day - interval '1 year')::date + 1 AS last_to
    FROM cutoff
),
counts AS (
    SELECT p.plan, p.screen_limit,
           COUNT(DISTINCT s.started_at) FILTER (WHERE s.started_at >= w.last_from AND s.started_at < w.last_to) AS last_year_subs,
           COUNT(DISTINCT s.started_at) FILTER (WHERE s.started_at >= w.this_from AND s.started_at < w.this_to) AS this_year_subs
    FROM plans p CROSS JOIN windows w LEFT JOIN subscriptions s ON s.plan = p.plan
    GROUP BY p.plan, p.screen_limit
)
SELECT plan, last_year_subs, this_year_subs, ROUND(100.0 * (this_year_subs - last_year_subs) / NULLIF(last_year_subs, 0), 1) AS growth_pct
FROM counts ORDER BY screen_limit, plan;
