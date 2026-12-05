-- Subtracts day-of-month numbers instead of dates, which goes wrong when the delivery is in a later month.
SELECT shipment_id, promised_date, delivered_at,
       EXTRACT(DAY FROM delivered_at) - EXTRACT(DAY FROM promised_date) AS days_late
FROM shipments
WHERE delivered_at::date > promised_date;
