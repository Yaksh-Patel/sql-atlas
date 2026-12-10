-- Tests only discharged_at > shift_at: for a patient still on the ward discharged_at is NULL, the test is NULL, and they are never counted.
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
      AND s.admitted_at <= c.shift_at
      AND s.discharged_at > c.shift_at
GROUP BY w.ward_id, c.shift_at;
