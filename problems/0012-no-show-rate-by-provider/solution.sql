SELECT provider_id,
       ROUND(100.0 * COUNT(*) FILTER (WHERE status = 'no_show') / COUNT(*), 1) AS no_show_pct
FROM appointments
WHERE status IN ('completed', 'no_show')
GROUP BY provider_id;
