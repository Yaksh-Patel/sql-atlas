-- Uses > instead of >= against the next midnight, so a delivery at exactly 00:00 the day after is treated as on time.
SELECT shipment_id, promised_date, delivered_at, delivered_at::date - promised_date AS days_late
FROM shipments
WHERE delivered_at > promised_date + INTERVAL '1 day';
