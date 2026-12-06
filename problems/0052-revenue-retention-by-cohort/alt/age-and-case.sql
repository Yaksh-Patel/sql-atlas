-- Finds each viewer's first payment with DISTINCT ON, counts whole months with age() between month starts, and pivots with SUM(CASE … ELSE 0 END).
WITH paid AS (
    SELECT s.viewer_id, p.paid_at, p.amount_pence
    FROM payments p
    JOIN subscriptions s ON s.subscription_id = p.subscription_id
    WHERE p.amount_pence > 0
),
first_paid AS (
    SELECT DISTINCT ON (viewer_id) viewer_id, date_trunc('month', paid_at) AS cohort_start
    FROM paid
    ORDER BY viewer_id, paid_at
),
by_month AS (
    SELECT f.cohort_start, f.viewer_id, p.amount_pence,
           EXTRACT(YEAR  FROM age(date_trunc('month', p.paid_at), f.cohort_start)) * 12
         + EXTRACT(MONTH FROM age(date_trunc('month', p.paid_at), f.cohort_start)) AS month_number
    FROM paid p
    JOIN first_paid f ON f.viewer_id = p.viewer_id
),
matrix AS (
    SELECT cohort_start,
           COUNT(DISTINCT viewer_id) AS subscribers,
           SUM(CASE WHEN month_number = 0 THEN amount_pence ELSE 0 END) AS rev_0,
           SUM(CASE WHEN month_number = 1 THEN amount_pence ELSE 0 END) AS rev_1,
           SUM(CASE WHEN month_number = 2 THEN amount_pence ELSE 0 END) AS rev_2,
           SUM(CASE WHEN month_number = 3 THEN amount_pence ELSE 0 END) AS rev_3
    FROM by_month
    GROUP BY cohort_start
),
data_end AS (
    SELECT date_trunc('month', MAX(paid_at)) AS last_start FROM paid
)
SELECT m.cohort_start::date AS cohort_month,
       m.subscribers,
       ROUND(100.0 * m.rev_0 / m.rev_0, 1) AS month_0,
       CASE WHEN m.cohort_start + interval '1 month'  <= d.last_start THEN ROUND(100.0 * m.rev_1 / m.rev_0, 1) END AS month_1,
       CASE WHEN m.cohort_start + interval '2 months' <= d.last_start THEN ROUND(100.0 * m.rev_2 / m.rev_0, 1) END AS month_2,
       CASE WHEN m.cohort_start + interval '3 months' <= d.last_start THEN ROUND(100.0 * m.rev_3 / m.rev_0, 1) END AS month_3
FROM matrix m
CROSS JOIN data_end d
ORDER BY cohort_month;
