-- No window function: join each row to the same campaign's rows from six days earlier up to its own date, then add them up.
SELECT d.campaign_id,
       d.spend_date,
       d.amount,
       SUM(w.amount) AS spend_7d
FROM daily_spend AS d
JOIN daily_spend AS w
  ON w.campaign_id = d.campaign_id
 AND w.spend_date BETWEEN d.spend_date - 6 AND d.spend_date
GROUP BY d.campaign_id, d.spend_date, d.amount
ORDER BY d.campaign_id, d.spend_date;
