-- The period's days are taken from the dates someone was admitted or discharged: a day with neither gets no shift changes.
WITH days AS (
    SELECT admitted_at::date AS day FROM stays UNION SELECT discharged_at::date FROM stays WHERE discharged_at IS NOT NULL),
shift_changes AS (
    SELECT days.day + h.t AS shift_at FROM days CROSS JOIN report_period p CROSS JOIN (VALUES (time '07:00'), (time '15:00'), (time '23:00')) AS h(t)
    WHERE days.day BETWEEN p.first_day AND p.last_day)
SELECT w.ward_id, c.shift_at, COUNT(s.stay_id) AS patients
FROM wards w CROSS JOIN shift_changes c
LEFT JOIN stays s ON s.ward_id = w.ward_id AND s.admitted_at <= c.shift_at AND (s.discharged_at > c.shift_at OR s.discharged_at IS NULL)
GROUP BY w.ward_id, c.shift_at;
