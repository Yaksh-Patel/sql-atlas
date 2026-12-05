-- Average a 0/1 flag: AVG of an integer returns numeric, so there is no integer division.
SELECT provider_id,
       ROUND(100 * AVG(CASE WHEN status = 'no_show' THEN 1 ELSE 0 END), 1) AS no_show_pct
FROM appointments
WHERE status IN ('completed', 'no_show')
GROUP BY provider_id;
