-- Count both parts over every appointment with FILTER, and drop providers with nothing finished in HAVING.
SELECT provider_id,
       ROUND(100.0 * COUNT(*) FILTER (WHERE status = 'no_show')
             / NULLIF(COUNT(*) FILTER (WHERE status IN ('completed', 'no_show')), 0), 1) AS no_show_pct
FROM appointments
GROUP BY provider_id
HAVING COUNT(*) FILTER (WHERE status IN ('completed', 'no_show')) > 0;
