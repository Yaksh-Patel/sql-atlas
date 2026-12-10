-- Compares each paid month with the viewer's previous PAID month (LAG over their charges only), so a gap is invisible: nobody churns in it and nobody comes back from it.
WITH charges AS (
    SELECT s.viewer_id, p.paid_at, p.amount_pence,
           date_trunc('month', p.paid_at)::date AS month
    FROM payments p
    JOIN subscriptions s ON s.subscription_id = p.subscription_id
    WHERE p.amount_pence > 0
),
viewer_mrr AS (
    SELECT DISTINCT ON (viewer_id, month) viewer_id, month, amount_pence AS mrr
    FROM charges
    ORDER BY viewer_id, month, paid_at DESC
),
calendar AS (
    SELECT generate_series(MIN(month), MAX(month), interval '1 month')::date AS month
    FROM viewer_mrr
),
moves AS (
    SELECT viewer_id, month, mrr,
           LAG(mrr)    OVER (PARTITION BY viewer_id ORDER BY month) AS prev_mrr,
           LEAD(month) OVER (PARTITION BY viewer_id ORDER BY month) AS next_month
    FROM viewer_mrr
),
churn AS (
    -- After a viewer's last paid month, they churn the month after.
    SELECT (month + interval '1 month')::date AS month, mrr
    FROM moves
    WHERE next_month IS NULL
)
SELECT c.month,
       COALESCE((SELECT SUM(mrr) FROM moves m WHERE m.month = c.month AND m.prev_mrr IS NULL), 0) AS new_mrr,
       COALESCE((SELECT SUM(mrr - prev_mrr) FROM moves m WHERE m.month = c.month AND mrr > prev_mrr), 0) AS expansion_mrr,
       COALESCE((SELECT SUM(prev_mrr - mrr) FROM moves m WHERE m.month = c.month AND mrr < prev_mrr), 0) AS contraction_mrr,
       COALESCE((SELECT SUM(mrr) FROM churn h WHERE h.month = c.month), 0) AS churned_mrr,
       0 AS reactivated_mrr,
       COALESCE((SELECT SUM(mrr) FROM moves m WHERE m.month = c.month), 0) AS closing_mrr
FROM calendar c
ORDER BY c.month;
