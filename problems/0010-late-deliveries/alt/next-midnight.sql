-- Compares the timestamp with midnight at the start of the day after the promised date, and takes the day part of the interval.
SELECT shipment_id,
       promised_date,
       delivered_at,
       EXTRACT(DAY FROM delivered_at - promised_date)::int AS days_late
FROM shipments
WHERE delivered_at >= promised_date + 1;
