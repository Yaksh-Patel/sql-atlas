-- Totals each Monday-to-Sunday calendar week instead of the seven days ending on the row's date.
SELECT campaign_id,
       spend_date,
       amount,
       SUM(amount) OVER (PARTITION BY campaign_id, date_trunc('week', spend_date)) AS spend_7d
FROM daily_spend
ORDER BY campaign_id, spend_date;
