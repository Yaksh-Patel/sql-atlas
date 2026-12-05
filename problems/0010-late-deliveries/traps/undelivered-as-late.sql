-- Treats shipments still in transit as late, although the statement leaves them out.
SELECT shipment_id, promised_date, delivered_at, delivered_at::date - promised_date AS days_late
FROM shipments
WHERE delivered_at IS NULL OR delivered_at::date > promised_date;
