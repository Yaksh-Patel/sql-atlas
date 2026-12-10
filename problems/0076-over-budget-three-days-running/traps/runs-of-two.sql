-- Keeps runs with HAVING COUNT(*) >= 2, so two days over the cap in a row are reported too.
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
keyed AS (
    SELECT *, spend_day - (ROW_NUMBER() OVER (PARTITION BY campaign_id ORDER BY spend_day))::int AS run_key
    FROM over_days
)
SELECT campaign_id, MIN(spend_day) AS first_day, MAX(spend_day) AS last_day,
       COUNT(*) AS days, SUM(over_by) AS overspend
FROM keyed
GROUP BY campaign_id, run_key
HAVING COUNT(*) >= 2
ORDER BY campaign_id, first_day;
