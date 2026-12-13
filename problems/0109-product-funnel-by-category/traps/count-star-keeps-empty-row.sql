-- Counts each step's products in its own subquery and attaches it to the category list with a LEFT JOIN, then uses COUNT(*): a category with nothing viewed still has its one empty row, so it shows 1 viewed and a 0.0 rate.
WITH categories AS (
    SELECT category, COUNT(*) AS products
    FROM products
    WHERE category IS NOT NULL
    GROUP BY category
),
steps AS (
    SELECT DISTINCT p.category, e.product_id, e.event_type
    FROM product_events e
    JOIN products p ON p.product_id = e.product_id
    WHERE e.occurred_at >= '2025-01-01' AND e.occurred_at < '2026-01-01'
),
viewed AS (
    SELECT c.category, COUNT(*) AS viewed
    FROM categories c
    LEFT JOIN steps s ON s.category = c.category AND s.event_type = 'view'
    GROUP BY c.category
)
SELECT c.category,
       c.products,
       v.viewed,
       (SELECT COUNT(*) FROM steps s WHERE s.category = c.category AND s.event_type = 'basket_add') AS basketed,
       (SELECT COUNT(*) FROM steps s WHERE s.category = c.category AND s.event_type = 'purchase')   AS bought,
       ROUND(100.0 * (SELECT COUNT(*) FROM steps s WHERE s.category = c.category AND s.event_type = 'purchase')
             / NULLIF(v.viewed, 0), 1) AS buy_rate_pct
FROM categories c
JOIN viewed v ON v.category = c.category
ORDER BY buy_rate_pct DESC NULLS LAST, c.category;
