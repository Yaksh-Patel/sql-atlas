-- Keep the rows of the cut-off's year and the year before whose (month, day) is no later than the cut-off's, then count each year with SUM(CASE …) per plan.
WITH cutoff AS (
    SELECT MAX(started_at)::date AS cut_day FROM subscriptions
),
in_window AS (
    -- (2, 29) <= (2, 29) keeps all of a 28-day February; (2, 29) > (2, 28) drops a leap day.
    SELECT s.plan,
           EXTRACT(YEAR FROM c.cut_day) - EXTRACT(YEAR FROM s.started_at) AS years_back
    FROM subscriptions s
    CROSS JOIN cutoff c
    WHERE EXTRACT(YEAR FROM s.started_at) IN (EXTRACT(YEAR FROM c.cut_day), EXTRACT(YEAR FROM c.cut_day) - 1)
      AND (EXTRACT(MONTH FROM s.started_at), EXTRACT(DAY FROM s.started_at))
       <= (EXTRACT(MONTH FROM c.cut_day), EXTRACT(DAY FROM c.cut_day))
),
counts AS (
    SELECT p.plan, p.screen_limit,
           SUM(CASE WHEN w.years_back = 1 THEN 1 ELSE 0 END) AS last_year_subs,
           SUM(CASE WHEN w.years_back = 0 THEN 1 ELSE 0 END) AS this_year_subs
    FROM plans p
    LEFT JOIN in_window w ON w.plan = p.plan
    GROUP BY p.plan, p.screen_limit
)
SELECT plan, last_year_subs, this_year_subs,
       CASE WHEN last_year_subs > 0
            THEN ROUND(100.0 * (this_year_subs - last_year_subs) / last_year_subs, 1)
       END AS growth_pct
FROM counts
ORDER BY screen_limit, plan;
