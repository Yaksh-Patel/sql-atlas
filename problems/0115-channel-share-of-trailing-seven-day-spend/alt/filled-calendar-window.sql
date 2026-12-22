-- Fill every date from 26 May with 0 per channel, so a seven-row frame is seven days, and drop the May rows last.
WITH grid AS (
    SELECT g.d::date AS day, c.channel
    FROM generate_series(date '2025-05-26', date '2025-06-10', interval '1 day') AS g(d)
    CROSS JOIN (SELECT DISTINCT channel FROM campaigns) AS c
),
daily AS (
    SELECT k.channel, ds.spend_date, SUM(ds.amount) AS amount
    FROM daily_spend AS ds
    JOIN campaigns AS k ON k.campaign_id = ds.campaign_id
    GROUP BY k.channel, ds.spend_date
),
seven_days AS (
    SELECT g.day, g.channel,
           SUM(COALESCE(d.amount, 0)) OVER (
               PARTITION BY g.channel ORDER BY g.day
               ROWS BETWEEN 6 PRECEDING AND CURRENT ROW
           ) AS spend_7d
    FROM grid AS g
    LEFT JOIN daily AS d ON d.channel = g.channel AND d.spend_date = g.day
)
SELECT day, channel, spend_7d,
       ROUND(100 * spend_7d / NULLIF(SUM(spend_7d) OVER (PARTITION BY day), 0), 1) AS share_pct
FROM seven_days
WHERE day >= '2025-06-01'
ORDER BY day, channel;
