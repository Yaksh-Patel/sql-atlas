-- NOT IN made safe by filtering the NULL customer_ids out of the subquery; the window is counted in days before the report date.
SELECT c.customer_id,
       c.email
FROM customers c
WHERE DATE '2026-07-01' - c.last_order_at::date BETWEEN 90 AND 180
  AND NOT (c.unsubscribed_at < '2026-07-01' AND c.unsubscribed_at IS NOT NULL)
  AND c.marketing_opt_in = true
  AND (c.is_vip OR c.country = 'GB' OR c.country = 'IE')
  AND c.customer_id NOT IN (
      SELECT customer_id
      FROM suppression_list
      WHERE customer_id IS NOT NULL
  )
ORDER BY c.customer_id;
