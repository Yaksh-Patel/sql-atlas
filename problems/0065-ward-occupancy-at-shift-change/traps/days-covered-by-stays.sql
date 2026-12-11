-- The period's days are taken from the days that stays cover: a day with nobody in the unit gets no shift changes.
WITH days AS (
    SELECT DISTINCT d::date AS day
    FROM stays s CROSS JOIN report_period p
    CROSS JOIN generate_series(s.admitted_at::date, COALESCE(s.discharged_at::date, p.last_day), interval '1 day') AS d
    WHERE d::date BETWEEN p.first_day AND p.last_day),
shift_changes AS (
    SELECT days.day + h.t AS shift_at FROM days CROSS JOIN (VALUES (time '07:00'), (time '15:00'), (time '23:00')) AS h(t))
SELECT w.ward_id, c.shift_at, COUNT(s.stay_id) AS patients
FROM wards w CROSS JOIN shift_changes c
LEFT JOIN stays s ON s.ward_id = w.ward_id AND s.admitted_at <= c.shift_at AND (s.discharged_at > c.shift_at OR s.discharged_at IS NULL)
GROUP BY w.ward_id, c.shift_at;
