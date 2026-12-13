-- Uses a BETWEEN up to '2025-12-31', which stops at midnight at the start of 31 December and loses that day's events.
SELECT p.category,
       COUNT(DISTINCT p.product_id) AS products,
       COUNT(DISTINCT e.product_id) FILTER (WHERE e.event_type = 'view')       AS viewed,
       COUNT(DISTINCT e.product_id) FILTER (WHERE e.event_type = 'basket_add') AS basketed,
       COUNT(DISTINCT e.product_id) FILTER (WHERE e.event_type = 'purchase')   AS bought,
       ROUND(100.0 * COUNT(DISTINCT e.product_id) FILTER (WHERE e.event_type = 'purchase')
             / NULLIF(COUNT(DISTINCT e.product_id) FILTER (WHERE e.event_type = 'view'), 0), 1) AS buy_rate_pct
FROM products p
LEFT JOIN product_events e
       ON e.product_id = p.product_id
      AND e.occurred_at BETWEEN '2025-01-01' AND '2025-12-31'
WHERE p.category IS NOT NULL
GROUP BY p.category
ORDER BY buy_rate_pct DESC NULLS LAST, p.category;
