-- Turns every missing month into 0.0, including months after the data ends, which should be NULL.
WITH paid AS (
    SELECT s.viewer_id, p.paid_at, p.amount_pence
    FROM payments p
    JOIN subscriptions s ON s.subscription_id = p.subscription_id
    WHERE p.amount_pence > 0
),
cohorts AS (
    SELECT viewer_id, date_trunc('month', MIN(paid_at))::date AS cohort_month
    FROM paid
    GROUP BY viewer_id
),
by_month AS (
    SELECT c.cohort_month, c.viewer_id, p.amount_pence,
           (EXTRACT(YEAR FROM p.paid_at) - EXTRACT(YEAR FROM c.cohort_month)) * 12
         + (EXTRACT(MONTH FROM p.paid_at) - EXTRACT(MONTH FROM c.cohort_month)) AS month_number
    FROM paid p
    JOIN cohorts c ON c.viewer_id = p.viewer_id
),
matrix AS (
    SELECT cohort_month,
           COUNT(DISTINCT viewer_id) AS subscribers,
           SUM(amount_pence) FILTER (WHERE month_number = 0)              AS rev_0,
           COALESCE(SUM(amount_pence) FILTER (WHERE month_number = 1), 0) AS rev_1,
           COALESCE(SUM(amount_pence) FILTER (WHERE month_number = 2), 0) AS rev_2,
           COALESCE(SUM(amount_pence) FILTER (WHERE month_number = 3), 0) AS rev_3
    FROM by_month
    GROUP BY cohort_month
)
SELECT cohort_month,
       subscribers,
       ROUND(100.0 * rev_0 / rev_0, 1) AS month_0,
       ROUND(100.0 * rev_1 / rev_0, 1) AS month_1,
       ROUND(100.0 * rev_2 / rev_0, 1) AS month_2,
       ROUND(100.0 * rev_3 / rev_0, 1) AS month_3
FROM matrix
ORDER BY cohort_month;
