-- Self-join, then SUM(DISTINCT …) to stop the join "double-counting": two days in one week with the same amount are counted once.
SELECT d.campaign_id,
       d.spend_date,
       d.amount,
       SUM(DISTINCT w.amount) AS spend_7d
FROM daily_spend AS d
JOIN daily_spend AS w
  ON w.campaign_id = d.campaign_id
 AND w.spend_date BETWEEN d.spend_date - 6 AND d.spend_date
GROUP BY d.campaign_id, d.spend_date, d.amount
ORDER BY d.campaign_id, d.spend_date;
