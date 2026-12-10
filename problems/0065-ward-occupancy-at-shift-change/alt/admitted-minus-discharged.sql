-- Patients on the ward at t = stays admitted by t minus stays already discharged by t; a NULL discharge never counts as discharged.
WITH shift_changes AS (
    SELECT g.shift_at
    FROM report_period p
    CROSS JOIN generate_series(p.first_day + time '07:00',
                               p.last_day + time '23:00',
                               interval '8 hours') AS g(shift_at)
)
SELECT w.ward_id,
       c.shift_at,
       COUNT(s.stay_id) - COUNT(*) FILTER (WHERE s.discharged_at <= c.shift_at) AS patients
FROM wards w
CROSS JOIN shift_changes c
LEFT JOIN stays s
       ON s.ward_id = w.ward_id
      AND s.admitted_at <= c.shift_at
GROUP BY w.ward_id, c.shift_at;
