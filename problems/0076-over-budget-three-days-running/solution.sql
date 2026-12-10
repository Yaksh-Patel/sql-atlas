WITH daily AS (
    -- One row per campaign per calendar date with charges.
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
keyed AS (
    -- Date minus position is constant along consecutive dates and jumps at any missing date.
    SELECT campaign_id, spend_day, over_by,
           spend_day - (ROW_NUMBER() OVER (PARTITION BY campaign_id ORDER BY spend_day))::int AS run_key
    FROM over_days
)
SELECT campaign_id,
       MIN(spend_day) AS first_day,
       MAX(spend_day) AS last_day,
       COUNT(*)       AS days,
       SUM(over_by)   AS overspend
FROM keyed
GROUP BY campaign_id, run_key
HAVING COUNT(*) >= 3
ORDER BY campaign_id, first_day;
