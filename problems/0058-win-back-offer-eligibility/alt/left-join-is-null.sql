-- Anti-join written as LEFT JOIN … WHERE s.customer_id IS NULL; the window compares the order's date with BETWEEN, and COALESCE and IS TRUE handle the NULLs.
SELECT c.customer_id,
       c.email
FROM customers c
LEFT JOIN suppression_list s ON s.customer_id = c.customer_id
WHERE s.customer_id IS NULL
  AND c.last_order_at::date BETWEEN DATE '2026-01-02' AND DATE '2026-04-02'
  AND COALESCE(c.unsubscribed_at >= '2026-07-01', true)
  AND c.marketing_opt_in IS TRUE
  AND (c.country IN ('GB', 'IE') OR c.is_vip)
ORDER BY c.customer_id;
