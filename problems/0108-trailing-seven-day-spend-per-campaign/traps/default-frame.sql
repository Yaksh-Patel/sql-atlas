-- No frame clause. With ORDER BY the default frame runs from the campaign's first day, so this is a running total, not a seven-day one.
SELECT campaign_id,
       spend_date,
       amount,
       SUM(amount) OVER (PARTITION BY campaign_id ORDER BY spend_date) AS spend_7d
FROM daily_spend
ORDER BY campaign_id, spend_date;
