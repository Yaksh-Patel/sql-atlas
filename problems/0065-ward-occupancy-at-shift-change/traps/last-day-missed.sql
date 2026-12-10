-- Ends the series at last_day itself, which as a timestamp is midnight at the start of that day, so the last day's three shift changes are missing.
WITH shift_changes AS (
    SELECT g.shift_at
    FROM report_period p
    CROSS JOIN generate_series(p.first_day + time '07:00',
                               p.last_day::timestamp,
                               interval '8 hours') AS g(shift_at)
)
SELECT w.ward_id,
       c.shift_at,
       COUNT(s.stay_id) AS patients
FROM wards w
CROSS JOIN shift_changes c
LEFT JOIN stays s
       ON s.ward_id = w.ward_id
      AND s.admitted_at <= c.shift_at
      AND (s.discharged_at > c.shift_at OR s.discharged_at IS NULL)
GROUP BY w.ward_id, c.shift_at;
