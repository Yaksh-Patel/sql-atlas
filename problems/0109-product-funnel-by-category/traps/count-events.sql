-- Counts event rows instead of different products, so a product viewed five times counts as five viewed products.
SELECT p.category,
       COUNT(DISTINCT p.product_id) AS products,
       COUNT(*) FILTER (WHERE e.event_type = 'view')       AS viewed,
       COUNT(*) FILTER (WHERE e.event_type = 'basket_add') AS basketed,
       COUNT(*) FILTER (WHERE e.event_type = 'purchase')   AS bought,
       ROUND(100.0 * COUNT(*) FILTER (WHERE e.event_type = 'purchase')
             / NULLIF(COUNT(*) FILTER (WHERE e.event_type = 'view'), 0), 1) AS buy_rate_pct
FROM products p
LEFT JOIN product_events e
       ON e.product_id = p.product_id
      AND e.occurred_at >= '2025-01-01'
      AND e.occurred_at <  '2026-01-01'
WHERE p.category IS NOT NULL
GROUP BY p.category
ORDER BY buy_rate_pct DESC NULLS LAST, p.category;
