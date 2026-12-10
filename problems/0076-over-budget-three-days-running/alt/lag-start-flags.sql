-- Sum the charges per day, keep the over-budget days, flag each day that doesn't follow the previous over-budget day by exactly one date with LAG, and number the runs with a running sum of the flags.
WITH daily AS (
    SELECT campaign_id, charged_at::date AS spend_day, SUM(amount) AS day_spend
    FROM ad_charges
    GROUP BY campaign_id, charged_at::date
),
over_days AS (
    SELECT d.campaign_id, d.spend_day, d.day_spend - c.daily_cap AS over_by
    FROM daily d
    JOIN campaigns c ON c.campaign_id = d.campaign_id
    WHERE d.day_spend > c.daily_cap
),
flagged AS (
    SELECT *,
           CASE WHEN spend_day - LAG(spend_day) OVER (PARTITION BY campaign_id ORDER BY spend_day) = 1
                THEN 0 ELSE 1 END AS starts_run
    FROM over_days
),
numbered AS (
    SELECT *, SUM(starts_run) OVER (PARTITION BY campaign_id ORDER BY spend_day) AS run_no
    FROM flagged
)
SELECT campaign_id, MIN(spend_day) AS first_day, MAX(spend_day) AS last_day,
       COUNT(*) AS days, SUM(over_by) AS overspend
FROM numbered
GROUP BY campaign_id, run_no
HAVING COUNT(*) >= 3
ORDER BY campaign_id, first_day;
