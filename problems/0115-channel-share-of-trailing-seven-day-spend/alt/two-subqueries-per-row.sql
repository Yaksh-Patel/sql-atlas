-- No window function: for each day and channel, look up the channel's seven-day total and the seven-day total of all channels.
SELECT g.d::date AS day,
       c.channel,
       ch.spend AS spend_7d,
       ROUND(100 * ch.spend / NULLIF(al.spend, 0), 1) AS share_pct
FROM generate_series(date '2025-06-01', date '2025-06-10', interval '1 day') AS g(d)
CROSS JOIN (SELECT DISTINCT channel FROM campaigns) AS c
CROSS JOIN LATERAL (
    SELECT COALESCE(SUM(ds.amount), 0) AS spend
    FROM daily_spend AS ds
    JOIN campaigns AS k ON k.campaign_id = ds.campaign_id
    WHERE k.channel = c.channel
      AND ds.spend_date BETWEEN g.d::date - 6 AND g.d::date
) AS ch
CROSS JOIN LATERAL (
    SELECT SUM(ds.amount) AS spend
    FROM daily_spend AS ds
    WHERE ds.spend_date BETWEEN g.d::date - 6 AND g.d::date
) AS al
ORDER BY day, channel;
