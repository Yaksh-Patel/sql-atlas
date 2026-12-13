-- Fill in every date of each campaign's span with 0, so seven rows really are seven days, then keep only the dates that had a row.
WITH spans AS (
    SELECT campaign_id, MIN(spend_date) AS first_day, MAX(spend_date) AS last_day
    FROM daily_spend
    GROUP BY campaign_id
),
calendar AS (
    SELECT s.campaign_id, g.d::date AS day
    FROM spans AS s
    CROSS JOIN LATERAL generate_series(s.first_day, s.last_day, interval '1 day') AS g(d)
),
filled AS (
    SELECT c.campaign_id, c.day, d.amount,
           SUM(COALESCE(d.amount, 0)) OVER (
               PARTITION BY c.campaign_id ORDER BY c.day
               ROWS BETWEEN 6 PRECEDING AND CURRENT ROW
           ) AS spend_7d
    FROM calendar AS c
    LEFT JOIN daily_spend AS d
           ON d.campaign_id = c.campaign_id AND d.spend_date = c.day
)
SELECT campaign_id, day AS spend_date, amount, spend_7d
FROM filled
WHERE amount IS NOT NULL
ORDER BY campaign_id, spend_date;
