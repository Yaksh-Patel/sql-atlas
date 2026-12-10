-- Works per subscription instead of per viewer, so a plan change shows as one subscription churning and another starting, and a viewer coming back on a new subscription counts as new.
WITH charges AS (
    -- Refunds are left out, and all of a viewer's subscriptions count as one subscriber.
    SELECT s.subscription_id AS viewer_id, p.paid_at, p.amount_pence,
           date_trunc('month', p.paid_at)::date AS month
    FROM payments p
    JOIN subscriptions s ON s.subscription_id = p.subscription_id
    WHERE p.amount_pence > 0
),
viewer_mrr AS (
    -- A viewer's MRR for a month is the last charge they paid in it.
    SELECT DISTINCT ON (viewer_id, month) viewer_id, month, amount_pence AS mrr
    FROM charges
    ORDER BY viewer_id, month, paid_at DESC
),
calendar AS (
    SELECT generate_series(MIN(month), MAX(month), interval '1 month')::date AS month
    FROM viewer_mrr
),
grid AS (
    -- Every viewer in every calendar month from their first paid month to the end of the data,
    -- with 0 in the months they paid nothing, so the month before is always one row back.
    SELECT f.viewer_id, f.first_month, c.month, COALESCE(v.mrr, 0) AS mrr
    FROM (SELECT viewer_id, MIN(month) AS first_month FROM viewer_mrr GROUP BY viewer_id) f
    JOIN calendar c ON c.month >= f.first_month
    LEFT JOIN viewer_mrr v ON v.viewer_id = f.viewer_id AND v.month = c.month
),
moves AS (
    SELECT viewer_id, first_month, month, mrr,
           LAG(mrr, 1, 0) OVER (PARTITION BY viewer_id ORDER BY month) AS prev_mrr
    FROM grid
)
SELECT month,
       COALESCE(SUM(mrr) FILTER (WHERE month = first_month), 0)                           AS new_mrr,
       COALESCE(SUM(mrr - prev_mrr) FILTER (WHERE prev_mrr > 0 AND mrr > prev_mrr), 0)     AS expansion_mrr,
       COALESCE(SUM(prev_mrr - mrr) FILTER (WHERE mrr > 0 AND mrr < prev_mrr), 0)         AS contraction_mrr,
       COALESCE(SUM(prev_mrr) FILTER (WHERE prev_mrr > 0 AND mrr = 0), 0)                 AS churned_mrr,
       COALESCE(SUM(mrr) FILTER (WHERE prev_mrr = 0 AND mrr > 0 AND month > first_month), 0) AS reactivated_mrr,
       SUM(mrr) AS closing_mrr
FROM moves
GROUP BY month
ORDER BY month;
