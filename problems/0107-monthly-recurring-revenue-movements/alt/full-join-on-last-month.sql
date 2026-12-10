-- Full-joins each viewer's month to the same viewer's month before it (no calendar grid), so a month with no charge after a paid one appears as churn; months past the end of the data are dropped, and a calendar keeps quiet months.
WITH paid AS (
    SELECT s.viewer_id, p.paid_at, p.amount_pence,
           date_trunc('month', p.paid_at)::date AS month,
           ROW_NUMBER() OVER (PARTITION BY s.viewer_id, date_trunc('month', p.paid_at)
                              ORDER BY p.paid_at DESC) AS rn
    FROM payments p
    JOIN subscriptions s ON s.subscription_id = p.subscription_id
    WHERE p.amount_pence > 0
),
vm AS (
    SELECT viewer_id, month, amount_pence AS mrr,
           MIN(month) OVER (PARTITION BY viewer_id) AS first_month
    FROM paid
    WHERE rn = 1
),
pairs AS (
    SELECT COALESCE(cur.viewer_id, prev.viewer_id)                       AS viewer_id,
           COALESCE(cur.month, (prev.month + interval '1 month')::date)  AS month,
           COALESCE(cur.first_month, prev.first_month)                   AS first_month,
           COALESCE(prev.mrr, 0)                                         AS prev_mrr,
           COALESCE(cur.mrr, 0)                                          AS mrr
    FROM vm cur
    FULL JOIN vm prev
      ON prev.viewer_id = cur.viewer_id
     AND prev.month = (cur.month - interval '1 month')::date
),
calendar AS (
    SELECT generate_series(MIN(month), MAX(month), interval '1 month')::date AS month FROM vm
)
SELECT c.month,
       COALESCE(SUM(CASE WHEN p.month = p.first_month THEN p.mrr END), 0)                    AS new_mrr,
       COALESCE(SUM(CASE WHEN p.prev_mrr > 0 AND p.mrr > p.prev_mrr THEN p.mrr - p.prev_mrr END), 0) AS expansion_mrr,
       COALESCE(SUM(CASE WHEN p.mrr > 0 AND p.mrr < p.prev_mrr THEN p.prev_mrr - p.mrr END), 0) AS contraction_mrr,
       COALESCE(SUM(CASE WHEN p.mrr = 0 THEN p.prev_mrr END), 0)                              AS churned_mrr,
       COALESCE(SUM(CASE WHEN p.prev_mrr = 0 AND p.month > p.first_month THEN p.mrr END), 0)  AS reactivated_mrr,
       COALESCE(SUM(p.mrr), 0)                                                                AS closing_mrr
FROM calendar c
LEFT JOIN pairs p ON p.month = c.month
GROUP BY c.month
ORDER BY c.month;
