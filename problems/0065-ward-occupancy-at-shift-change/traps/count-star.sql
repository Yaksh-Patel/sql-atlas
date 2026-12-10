-- COUNT(*) after the LEFT JOIN: an empty ward still has one row (with NULL stay columns), so it counts as 1 patient instead of 0.
WITH shift_changes AS (
    SELECT g.shift_at
    FROM report_period p
    CROSS JOIN generate_series(p.first_day + time '07:00',
                               p.last_day + time '23:00',
                               interval '8 hours') AS g(shift_at)
)
SELECT w.ward_id,
       c.shift_at,
       COUNT(*) AS patients
FROM wards w
CROSS JOIN shift_changes c
LEFT JOIN stays s
       ON s.ward_id = w.ward_id
      AND s.admitted_at <= c.shift_at
      AND (s.discharged_at > c.shift_at OR s.discharged_at IS NULL)
GROUP BY w.ward_id, c.shift_at;
