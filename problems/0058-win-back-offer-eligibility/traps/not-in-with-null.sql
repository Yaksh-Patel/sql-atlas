-- NOT IN (SELECT customer_id …) while the list holds a NULL customer_id: every comparison becomes unknown and nobody is returned.
SELECT c.customer_id,
       c.email
FROM customers c
WHERE c.last_order_at >= '2026-01-02'
  AND c.last_order_at <  '2026-04-03'
  AND (c.unsubscribed_at IS NULL OR c.unsubscribed_at >= '2026-07-01')
  AND c.marketing_opt_in
  AND (c.country IN ('GB', 'IE') OR c.is_vip)
  AND c.customer_id NOT IN (SELECT customer_id FROM suppression_list)
ORDER BY c.customer_id;
