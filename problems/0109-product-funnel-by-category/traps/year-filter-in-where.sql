-- Keeps the LEFT JOIN but tests the year in WHERE, which throws away the empty row of every product with no 2025 events: their category vanishes or its products count shrinks.
SELECT p.category,
       COUNT(DISTINCT p.product_id) AS products,
       COUNT(DISTINCT e.product_id) FILTER (WHERE e.event_type = 'view')       AS viewed,
       COUNT(DISTINCT e.product_id) FILTER (WHERE e.event_type = 'basket_add') AS basketed,
       COUNT(DISTINCT e.product_id) FILTER (WHERE e.event_type = 'purchase')   AS bought,
       ROUND(100.0 * COUNT(DISTINCT e.product_id) FILTER (WHERE e.event_type = 'purchase')
             / NULLIF(COUNT(DISTINCT e.product_id) FILTER (WHERE e.event_type = 'view'), 0), 1) AS buy_rate_pct
FROM products p
LEFT JOIN product_events e ON e.product_id = p.product_id
WHERE p.category IS NOT NULL
  AND e.occurred_at >= '2025-01-01'
  AND e.occurred_at <  '2026-01-01'
GROUP BY p.category
ORDER BY buy_rate_pct DESC NULLS LAST, p.category;
