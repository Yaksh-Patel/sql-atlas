-- Excludes cancellations but keeps still-scheduled appointments in the denominator.
SELECT provider_id,
       ROUND(100.0 * COUNT(*) FILTER (WHERE status = 'no_show') / COUNT(*), 1) AS no_show_pct
FROM appointments
WHERE status <> 'cancelled'
GROUP BY provider_id;
