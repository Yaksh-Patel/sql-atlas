-- Guards the division with NULLIF but never drops providers with no finished appointments: they appear with NULL.
SELECT provider_id,
       ROUND(100.0 * COUNT(*) FILTER (WHERE status = 'no_show')
             / NULLIF(COUNT(*) FILTER (WHERE status IN ('completed', 'no_show')), 0), 1) AS no_show_pct
FROM appointments
GROUP BY provider_id;
