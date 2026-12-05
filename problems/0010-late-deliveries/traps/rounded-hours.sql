-- Measures elapsed time from midnight of the promised date and rounds it, so an evening delivery rounds up a day.
SELECT shipment_id, promised_date, delivered_at,
       ROUND(EXTRACT(EPOCH FROM delivered_at - promised_date) / 86400) AS days_late
FROM shipments
WHERE delivered_at::date > promised_date;
