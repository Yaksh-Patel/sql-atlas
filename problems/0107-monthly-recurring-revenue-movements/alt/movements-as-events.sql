-- No grid of empty months: LAG and LEAD over the months each viewer paid, checking whether the neighbouring paid month is the very next calendar month. Each movement becomes an event row (churn dated the month after), and the events are pivoted per month.
WITH vm AS (
    SELECT DISTINCT ON (s.viewer_id, date_trunc('month', p.paid_at))
           s.viewer_id, date_trunc('month', p.paid_at)::date AS month, p.amount_pence AS mrr
    FROM payments p
    JOIN subscriptions s USING (subscription_id)
    WHERE p.amount_pence > 0
    ORDER BY s.viewer_id, date_trunc('month', p.paid_at), p.paid_at DESC
),
marked AS (
    SELECT viewer_id, month, mrr,
           LAG(month)  OVER w AS prev_month,
           LAG(mrr)    OVER w AS prev_mrr,
           LEAD(month) OVER w AS next_month
    FROM vm
    WINDOW w AS (PARTITION BY viewer_id ORDER BY month)
),
bounds AS (
    SELECT MIN(month) AS first_month, MAX(month) AS last_month FROM vm
),
events AS (
    SELECT month,
           CASE WHEN prev_month IS NULL                             THEN 'new'
                WHEN prev_month < month - interval '1 month'        THEN 'reactivated'
                WHEN mrr > prev_mrr                                  THEN 'expansion'
                WHEN mrr < prev_mrr                                  THEN 'contraction'
           END AS kind,
           CASE WHEN prev_month IS NULL OR prev_month < month - interval '1 month' THEN mrr
                ELSE abs(mrr - prev_mrr)
           END AS amount
    FROM marked
    UNION ALL
    -- A paid month not followed by a paid month: churn in the month after, if the data reaches it.
    SELECT (m.month + interval '1 month')::date, 'churned', m.mrr
    FROM marked m
    CROSS JOIN bounds b
    WHERE (m.next_month IS NULL OR m.next_month > m.month + interval '1 month')
      AND m.month < b.last_month
),
calendar AS (
    SELECT generate_series(first_month, last_month, interval '1 month')::date AS month FROM bounds
)
SELECT c.month,
       COALESCE(SUM(e.amount) FILTER (WHERE e.kind = 'new'), 0)         AS new_mrr,
       COALESCE(SUM(e.amount) FILTER (WHERE e.kind = 'expansion'), 0)   AS expansion_mrr,
       COALESCE(SUM(e.amount) FILTER (WHERE e.kind = 'contraction'), 0) AS contraction_mrr,
       COALESCE(SUM(e.amount) FILTER (WHERE e.kind = 'churned'), 0)     AS churned_mrr,
       COALESCE(SUM(e.amount) FILTER (WHERE e.kind = 'reactivated'), 0) AS reactivated_mrr,
       (SELECT COALESCE(SUM(v.mrr), 0) FROM vm v WHERE v.month = c.month) AS closing_mrr
FROM calendar c
LEFT JOIN events e ON e.month = c.month
GROUP BY c.month
ORDER BY c.month;
