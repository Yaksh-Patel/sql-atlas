-- ROWS BETWEEN 6 PRECEDING AND CURRENT ROW is the last seven rows, not the last seven days: when the campaign skipped days, those rows reach back weeks.
SELECT campaign_id,
       spend_date,
       amount,
       SUM(amount) OVER (PARTITION BY campaign_id ORDER BY spend_date ROWS BETWEEN 6 PRECEDING AND CURRENT ROW) AS spend_7d
FROM daily_spend
ORDER BY campaign_id, spend_date;
