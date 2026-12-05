-- Divides by every appointment, so cancelled and future bookings dilute the rate.
SELECT provider_id,
       ROUND(100.0 * COUNT(*) FILTER (WHERE status = 'no_show') / COUNT(*), 1) AS no_show_pct
FROM appointments
GROUP BY provider_id;
