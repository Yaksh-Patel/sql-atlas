-- Rounds through a float: a share of exactly 12.25 goes to the even digit, 12.2, instead of 12.3.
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
SELECT day,
       channel,
       spend_7d,
       (ROUND((100 * spend_7d / NULLIF(SUM(spend_7d) OVER (PARTITION BY day), 0))::float8 * 10) / 10)::numeric AS share_pct
FROM seven_days
ORDER BY day, channel;
