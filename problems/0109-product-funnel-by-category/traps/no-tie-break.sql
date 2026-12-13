-- Counts one row per product first (as the flags approach does), then orders by the rate only: tied and blank rates come out in whatever order the grouping left them.
WITH product_steps AS (
    SELECT p.product_id,
           p.category,
           COALESCE(bool_or(e.event_type = 'view'), false)       AS viewed,
           COALESCE(bool_or(e.event_type = 'basket_add'), false) AS basketed,
           COALESCE(bool_or(e.event_type = 'purchase'), false)   AS bought
    FROM products p
    LEFT JOIN product_events e
           ON e.product_id = p.product_id
          AND e.occurred_at >= '2025-01-01'
          AND e.occurred_at <  '2026-01-01'
    WHERE p.category IS NOT NULL
    GROUP BY p.product_id, p.category
),
per_category AS (
    SELECT category,
           COUNT(*)                         AS products,
           COUNT(*) FILTER (WHERE viewed)   AS viewed,
           COUNT(*) FILTER (WHERE basketed) AS basketed,
           COUNT(*) FILTER (WHERE bought)   AS bought
    FROM product_steps
    GROUP BY category
)
SELECT category, products, viewed, basketed, bought,
       ROUND(100.0 * bought / NULLIF(viewed, 0), 1) AS buy_rate_pct
FROM per_category
ORDER BY buy_rate_pct DESC NULLS LAST;
