-- BETWEEN includes both ends, so a patient discharged or moved exactly at the handover still counts, and a patient moved between wards at that moment counts on both.
WITH shift_changes AS (
    SELECT g.shift_at
    FROM report_period p
    CROSS JOIN generate_series(p.first_day + time '07:00',
                               p.last_day + time '23:00',
                               interval '8 hours') AS g(shift_at)
)
SELECT w.ward_id,
       c.shift_at,
       COUNT(s.stay_id) AS patients
FROM wards w
CROSS JOIN shift_changes c
LEFT JOIN stays s
       ON s.ward_id = w.ward_id
      AND c.shift_at BETWEEN s.admitted_at AND COALESCE(s.discharged_at, 'infinity')
GROUP BY w.ward_id, c.shift_at;
