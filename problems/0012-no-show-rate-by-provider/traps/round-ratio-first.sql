-- Rounds the ratio to 2 places before scaling to a percentage: 1 in 3 becomes 33.00, not 33.3.
SELECT provider_id,
       ROUND(COUNT(*) FILTER (WHERE status = 'no_show')::numeric / COUNT(*), 2) * 100 AS no_show_pct
FROM appointments
WHERE status IN ('completed', 'no_show')
GROUP BY provider_id;
