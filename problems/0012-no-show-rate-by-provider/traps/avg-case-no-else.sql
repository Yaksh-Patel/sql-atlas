-- CASE without ELSE 0 gives NULL for completed visits, and AVG skips NULLs: every rate becomes 100 or NULL.
SELECT provider_id,
       ROUND(100 * AVG(CASE WHEN status = 'no_show' THEN 1 END), 1) AS no_show_pct
FROM appointments
WHERE status IN ('completed', 'no_show')
GROUP BY provider_id;
