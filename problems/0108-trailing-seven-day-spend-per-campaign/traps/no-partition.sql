-- No PARTITION BY: the window adds up every campaign's spend over those seven days, not just this campaign's.
SELECT campaign_id,
       spend_date,
       amount,
       SUM(amount) OVER (ORDER BY spend_date RANGE BETWEEN INTERVAL '6 days' PRECEDING AND CURRENT ROW) AS spend_7d
FROM daily_spend
ORDER BY campaign_id, spend_date;
