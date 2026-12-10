-- Builds the shift changes from a series of days and the three handover times, then counts each ward's patients with a correlated subquery.
WITH days AS (
    SELECT d::date AS day
    FROM report_period p
    CROSS JOIN generate_series(p.first_day, p.last_day, interval '1 day') AS d
),
shift_changes AS (
    SELECT days.day + h.handover AS shift_at
    FROM days
    CROSS JOIN (VALUES (time '07:00'), (time '15:00'), (time '23:00')) AS h(handover)
)
SELECT w.ward_id,
       c.shift_at,
       (SELECT COUNT(*)
        FROM stays s
        WHERE s.ward_id = w.ward_id
          AND s.admitted_at <= c.shift_at
          AND COALESCE(s.discharged_at, 'infinity') > c.shift_at) AS patients
FROM wards w
CROSS JOIN shift_changes c;
