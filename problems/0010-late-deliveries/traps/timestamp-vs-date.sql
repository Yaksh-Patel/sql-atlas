-- Compares the timestamp with the date directly: the date becomes midnight at its start, so any delivery during the promised day counts as late.
SELECT shipment_id, promised_date, delivered_at, delivered_at::date - promised_date AS days_late
FROM shipments
WHERE delivered_at > promised_date;
