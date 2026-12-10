-- Compares each charge with the daily cap instead of the day's total, so a day that goes over through several smaller charges is never flagged.
WITH over_days AS (
    SELECT ch.campaign_id, ch.charged_at::date AS spend_day, SUM(ch.amount - c.daily_cap) AS over_by
    FROM ad_charges ch
    JOIN campaigns c ON c.campaign_id = ch.campaign_id
    WHERE ch.amount > c.daily_cap
    GROUP BY ch.campaign_id, ch.charged_at::date
),
keyed AS (
    SELECT *, spend_day - (ROW_NUMBER() OVER (PARTITION BY campaign_id ORDER BY spend_day))::int AS run_key
    FROM over_days
)
SELECT campaign_id, MIN(spend_day) AS first_day, MAX(spend_day) AS last_day,
       COUNT(*) AS days, SUM(over_by) AS overspend
FROM keyed
GROUP BY campaign_id, run_key
HAVING COUNT(*) >= 3
ORDER BY campaign_id, first_day;
