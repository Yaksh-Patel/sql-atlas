-- Divide in double precision, then cast back to numeric to round: the cast keeps the shortest decimal form, so a half like 6.25 still rounds up.
SELECT provider_id,
       ROUND((COUNT(*) FILTER (WHERE status = 'no_show')::float8 / COUNT(*) * 100)::numeric, 1) AS no_show_pct
FROM appointments
WHERE status IN ('completed', 'no_show')
GROUP BY provider_id;
