-- Averages the seven single-day shares, so a day with little spend weighs as much as a day with a lot.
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
shares AS (
    SELECT g.day, g.channel, COALESCE(d.amount, 0) AS amount,
           100 * COALESCE(d.amount, 0) / NULLIF(SUM(d.amount) OVER (PARTITION BY g.day), 0) AS day_share
    FROM grid AS g
    LEFT JOIN daily AS d ON d.channel = g.channel AND d.spend_date = g.day
),
seven_days AS (
    SELECT day, channel,
           SUM(amount) OVER w AS spend_7d,
           AVG(day_share) OVER w AS avg_share
    FROM shares
    WINDOW w AS (PARTITION BY channel ORDER BY day ROWS BETWEEN 6 PRECEDING AND CURRENT ROW)
)
SELECT day, channel, spend_7d, ROUND(avg_share, 1) AS share_pct
FROM seven_days
WHERE day >= '2025-06-01'
ORDER BY day, channel;
