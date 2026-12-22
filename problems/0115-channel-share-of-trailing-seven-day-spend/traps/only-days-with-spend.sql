-- Windows over the spend rows with no day and channel grid: a channel with no spend that day has no row, and is missing from the day's total.
WITH daily AS (
    SELECT k.channel, ds.spend_date AS day, SUM(ds.amount) AS amount
    FROM daily_spend AS ds
    JOIN campaigns AS k ON k.campaign_id = ds.campaign_id
    GROUP BY k.channel, ds.spend_date
),
seven_days AS (
    SELECT day, channel,
           SUM(amount) OVER (PARTITION BY channel ORDER BY day
                             RANGE BETWEEN INTERVAL '6 days' PRECEDING AND CURRENT ROW) AS spend_7d
    FROM daily
)
SELECT day, channel, spend_7d,
       ROUND(100 * spend_7d / SUM(spend_7d) OVER (PARTITION BY day), 1) AS share_pct
FROM seven_days
WHERE day BETWEEN '2025-06-01' AND '2025-06-10'
ORDER BY day, channel;
