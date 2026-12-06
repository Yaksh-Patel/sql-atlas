-- Builds months 0 to 3 of every cohort with generate_series, adds up the payments that fall in each of those calendar months, then pivots the long result with MAX(…) FILTER.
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
sizes AS (
    SELECT cohort_month, COUNT(*) AS subscribers
    FROM cohorts
    GROUP BY cohort_month
),
cells AS (
    SELECT s.cohort_month, k.month_number,
           s.cohort_month + k.month_number * interval '1 month' AS month_start
    FROM sizes s
    CROSS JOIN generate_series(0, 3) AS k (month_number)
),
revenue AS (
    SELECT cl.cohort_month, cl.month_number, cl.month_start,
           COALESCE(SUM(p.amount_pence), 0) AS revenue
    FROM cells cl
    JOIN cohorts c ON c.cohort_month = cl.cohort_month
    LEFT JOIN paid p
           ON p.viewer_id = c.viewer_id
          AND p.paid_at >= cl.month_start
          AND p.paid_at <  cl.month_start + interval '1 month'
    GROUP BY cl.cohort_month, cl.month_number, cl.month_start
),
pct AS (
    SELECT cohort_month, month_number,
           CASE WHEN month_start <= (SELECT date_trunc('month', MAX(paid_at)) FROM paid)
                THEN ROUND(100.0 * revenue
                           / FIRST_VALUE(revenue) OVER (PARTITION BY cohort_month ORDER BY month_number), 1)
           END AS pct
    FROM revenue
)
SELECT p.cohort_month,
       s.subscribers,
       MAX(p.pct) FILTER (WHERE p.month_number = 0) AS month_0,
       MAX(p.pct) FILTER (WHERE p.month_number = 1) AS month_1,
       MAX(p.pct) FILTER (WHERE p.month_number = 2) AS month_2,
       MAX(p.pct) FILTER (WHERE p.month_number = 3) AS month_3
FROM pct p
JOIN sizes s ON s.cohort_month = p.cohort_month
GROUP BY p.cohort_month, s.subscribers
ORDER BY p.cohort_month;
