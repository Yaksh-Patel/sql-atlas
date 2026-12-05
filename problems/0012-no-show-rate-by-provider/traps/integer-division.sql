-- Integer division: COUNT / COUNT is bigint / bigint, which truncates to 0 (or 1) before the * 100.
SELECT provider_id,
       ROUND(COUNT(*) FILTER (WHERE status = 'no_show') / COUNT(*) * 100, 1) AS no_show_pct
FROM appointments
WHERE status IN ('completed', 'no_show')
GROUP BY provider_id;
