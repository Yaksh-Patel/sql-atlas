-- NOT (unsubscribed_at < '2026-07-01') reads right, but for a customer who never unsubscribed it is NOT NULL, which is NULL, so they are dropped.
SELECT c.customer_id,
       c.email
FROM customers c
WHERE c.last_order_at >= '2026-01-02'
  AND c.last_order_at <  '2026-04-03'
  AND NOT (c.unsubscribed_at < '2026-07-01')
  AND c.marketing_opt_in
  AND (c.country IN ('GB', 'IE') OR c.is_vip)
  AND NOT EXISTS (
      SELECT 1
      FROM suppression_list s
      WHERE s.customer_id = c.customer_id
  )
ORDER BY c.customer_id;
