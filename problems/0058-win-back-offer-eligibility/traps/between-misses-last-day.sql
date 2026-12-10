-- BETWEEN '2026-01-02' AND '2026-04-02' on a timestamp: the upper end is midnight at the start of 2 April, so orders later that day are missed.
SELECT c.customer_id,
       c.email
FROM customers c
WHERE c.last_order_at BETWEEN '2026-01-02' AND '2026-04-02'
  AND (c.unsubscribed_at IS NULL OR c.unsubscribed_at >= '2026-07-01')
  AND c.marketing_opt_in
  AND (c.country IN ('GB', 'IE') OR c.is_vip)
  AND NOT EXISTS (
      SELECT 1
      FROM suppression_list s
      WHERE s.customer_id = c.customer_id
  )
ORDER BY c.customer_id;
