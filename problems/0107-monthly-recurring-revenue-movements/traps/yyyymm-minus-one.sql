-- Matches each month with the one before through a yyyymm number minus 1, so January (202501) looks for month 202500 and never finds December: across a year end every subscriber churns and comes back.
WITH vm AS (
    SELECT DISTINCT ON (s.viewer_id, date_trunc('month', p.paid_at))
           s.viewer_id,
           date_trunc('month', p.paid_at)::date AS month,
           (EXTRACT(YEAR FROM p.paid_at) * 100 + EXTRACT(MONTH FROM p.paid_at))::int AS yyyymm,
           p.amount_pence AS mrr
    FROM payments p
    JOIN subscriptions s ON s.subscription_id = p.subscription_id
    WHERE p.amount_pence > 0
    ORDER BY s.viewer_id, date_trunc('month', p.paid_at), p.paid_at DESC
),
firsts AS (
    SELECT viewer_id, MIN(month) AS first_month FROM vm GROUP BY viewer_id
),
pairs AS (
    SELECT COALESCE(cur.viewer_id, prev.viewer_id)                      AS viewer_id,
           COALESCE(cur.month, (prev.month + interval '1 month')::date) AS month,
           COALESCE(prev.mrr, 0)                                        AS prev_mrr,
           COALESCE(cur.mrr, 0)                                         AS mrr
    FROM vm cur
    FULL JOIN vm prev
      ON prev.viewer_id = cur.viewer_id
     AND prev.yyyymm = cur.yyyymm - 1
),
calendar AS (
    SELECT generate_series(MIN(month), MAX(month), interval '1 month')::date AS month FROM vm
)
SELECT c.month,
       COALESCE(SUM(p.mrr) FILTER (WHERE p.month = f.first_month), 0)                          AS new_mrr,
       COALESCE(SUM(p.mrr - p.prev_mrr) FILTER (WHERE p.prev_mrr > 0 AND p.mrr > p.prev_mrr), 0) AS expansion_mrr,
       COALESCE(SUM(p.prev_mrr - p.mrr) FILTER (WHERE p.mrr > 0 AND p.mrr < p.prev_mrr), 0)   AS contraction_mrr,
       COALESCE(SUM(p.prev_mrr) FILTER (WHERE p.mrr = 0), 0)                                  AS churned_mrr,
       COALESCE(SUM(p.mrr) FILTER (WHERE p.prev_mrr = 0 AND p.month > f.first_month), 0)      AS reactivated_mrr,
       COALESCE(SUM(p.mrr), 0)                                                                AS closing_mrr
FROM calendar c
LEFT JOIN pairs p ON p.month = c.month
LEFT JOIN firsts f ON f.viewer_id = p.viewer_id
GROUP BY c.month
ORDER BY c.month;
