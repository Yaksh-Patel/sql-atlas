WITH paid AS (
    -- Refunds (negative amounts) are left out of everything, including the end of the data.
    SELECT s.viewer_id, p.paid_at, p.amount_pence
    FROM payments p
    JOIN subscriptions s ON s.subscription_id = p.subscription_id
    WHERE p.amount_pence > 0
),
cohorts AS (
    -- One cohort per viewer, however many subscriptions they have had.
    SELECT viewer_id, date_trunc('month', MIN(paid_at))::date AS cohort_month
    FROM paid
    GROUP BY viewer_id
),
by_month AS (
    -- Calendar months between the cohort month and the payment's month.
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
),
data_end AS (
    SELECT date_trunc('month', MAX(paid_at))::date AS last_month FROM paid
)
SELECT m.cohort_month,
       m.subscribers,
       ROUND(100.0 * m.rev_0 / m.rev_0, 1) AS month_0,
       CASE WHEN m.cohort_month + interval '1 month' <= d.last_month
            THEN ROUND(100.0 * m.rev_1 / m.rev_0, 1) END AS month_1,
       CASE WHEN m.cohort_month + interval '2 months' <= d.last_month
            THEN ROUND(100.0 * m.rev_2 / m.rev_0, 1) END AS month_2,
       CASE WHEN m.cohort_month + interval '3 months' <= d.last_month
            THEN ROUND(100.0 * m.rev_3 / m.rev_0, 1) END AS month_3
FROM matrix m
CROSS JOIN data_end d
ORDER BY m.cohort_month;
