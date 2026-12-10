-- Gets each day's total with a window SUM but keeps one row per charge, so the date-minus-row-number key moves within a day and splits runs of days with several charges.
WITH charges AS (
    SELECT ch.campaign_id, ch.charged_at, ch.charged_at::date AS spend_day, c.daily_cap,
           SUM(ch.amount) OVER (PARTITION BY ch.campaign_id, ch.charged_at::date) AS day_spend
    FROM ad_charges ch
    JOIN campaigns c ON c.campaign_id = ch.campaign_id
),
keyed AS (
    SELECT *, spend_day - (ROW_NUMBER() OVER (PARTITION BY campaign_id ORDER BY charged_at))::int AS run_key
    FROM charges
    WHERE day_spend > daily_cap
)
SELECT campaign_id, MIN(spend_day) AS first_day, MAX(spend_day) AS last_day,
       COUNT(DISTINCT spend_day) AS days,
       SUM(DISTINCT day_spend - daily_cap) AS overspend
FROM keyed
GROUP BY campaign_id, run_key
HAVING COUNT(DISTINCT spend_day) >= 3
ORDER BY campaign_id, first_day;
