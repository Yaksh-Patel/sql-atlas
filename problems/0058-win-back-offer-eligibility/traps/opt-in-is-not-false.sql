-- marketing_opt_in IS NOT FALSE: customers who were never asked (NULL) slip through as if they had said yes.
SELECT c.customer_id,
       c.email
FROM customers c
WHERE c.last_order_at >= '2026-01-02'
  AND c.last_order_at <  '2026-04-03'
  AND (c.unsubscribed_at IS NULL OR c.unsubscribed_at >= '2026-07-01')
  AND c.marketing_opt_in IS NOT FALSE
  AND (c.country IN ('GB', 'IE') OR c.is_vip)
  AND NOT EXISTS (
      SELECT 1
      FROM suppression_list s
      WHERE s.customer_id = c.customer_id
  )
ORDER BY c.customer_id;
