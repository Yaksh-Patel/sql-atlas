-- Uses COUNT(DISTINCT CASE … END) instead of FILTER, and a CASE instead of NULLIF to leave the rate blank when nothing was viewed.
SELECT p.category,
       COUNT(DISTINCT p.product_id) AS products,
       COUNT(DISTINCT CASE WHEN e.event_type = 'view'       THEN e.product_id END) AS viewed,
       COUNT(DISTINCT CASE WHEN e.event_type = 'basket_add' THEN e.product_id END) AS basketed,
       COUNT(DISTINCT CASE WHEN e.event_type = 'purchase'   THEN e.product_id END) AS bought,
       CASE WHEN COUNT(DISTINCT CASE WHEN e.event_type = 'view' THEN e.product_id END) > 0
            THEN ROUND(COUNT(DISTINCT CASE WHEN e.event_type = 'purchase' THEN e.product_id END) * 100.0
                       / COUNT(DISTINCT CASE WHEN e.event_type = 'view' THEN e.product_id END), 1)
       END AS buy_rate_pct
FROM products p
LEFT JOIN product_events e
       ON e.product_id = p.product_id
      AND EXTRACT(YEAR FROM e.occurred_at) = 2025
WHERE p.category IS NOT NULL
GROUP BY p.category
ORDER BY buy_rate_pct DESC NULLS LAST, p.category;
