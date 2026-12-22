-- Avoids dividing by zero by leaving out the days when no channel spent anything, so those rows are missing.
WITH seven_days AS (
    SELECT g.d::date AS day,
           c.channel,
           COALESCE(SUM(s.amount), 0) AS spend_7d
    FROM generate_series(date '2025-06-01', date '2025-06-10', interval '1 day') AS g(d)
    CROSS JOIN (SELECT DISTINCT channel FROM campaigns) AS c
    LEFT JOIN (
        SELECT k.channel, ds.spend_date, ds.amount
        FROM daily_spend AS ds
        JOIN campaigns AS k ON k.campaign_id = ds.campaign_id
    ) AS s
           ON s.channel = c.channel
          AND s.spend_date BETWEEN g.d::date - 6 AND g.d::date
    GROUP BY g.d, c.channel
)
SELECT * FROM (SELECT day,
       channel,
       spend_7d,
       ROUND(100 * spend_7d / NULLIF(SUM(spend_7d) OVER (PARTITION BY day), 0), 1) AS share_pct
FROM seven_days) AS t
WHERE share_pct IS NOT NULL
ORDER BY day, channel;
