-- Builds the run key from the day of the month, EXTRACT(DAY FROM …), instead of the date, so a run that crosses the end of a month splits in two.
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
    SELECT *,
           EXTRACT(DAY FROM spend_day)::int - ROW_NUMBER() OVER (PARTITION BY campaign_id ORDER BY spend_day) AS run_key
    FROM over_days
)
SELECT campaign_id, MIN(spend_day) AS first_day, MAX(spend_day) AS last_day,
       COUNT(*) AS days, SUM(over_by) AS overspend
FROM keyed
GROUP BY campaign_id, run_key
HAVING COUNT(*) >= 3
ORDER BY campaign_id, first_day;
