-- An inner join to stays: a ward and shift change with nobody on the ward has no matching stay, so the row disappears instead of showing 0.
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
JOIN stays s
  ON s.ward_id = w.ward_id
 AND s.admitted_at <= c.shift_at
 AND (s.discharged_at > c.shift_at OR s.discharged_at IS NULL)
GROUP BY w.ward_id, c.shift_at;
