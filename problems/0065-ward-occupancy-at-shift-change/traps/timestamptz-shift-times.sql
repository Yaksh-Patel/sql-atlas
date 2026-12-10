-- generate_series over two dates picks the timestamptz version, so the shift changes come out as timestamp with time zone ('2025-03-03 07:00:00+00') instead of a plain timestamp.
WITH shift_changes AS (
    SELECT d + h.offset_by AS shift_at
    FROM report_period p
    CROSS JOIN generate_series(p.first_day, p.last_day, interval '1 day') AS d
    CROSS JOIN (VALUES (interval '7 hours'), (interval '15 hours'), (interval '23 hours')) AS h(offset_by)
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
