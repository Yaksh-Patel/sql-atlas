-- Expands every absence into its days, keeps the working ones, then LEFT JOINs the counts back so an absence with none still gets 0.
WITH absence_days AS (
    SELECT a.absence_id, g.day::date AS day
    FROM absences a
    CROSS JOIN LATERAL generate_series(a.starts_on, a.ends_on, interval '1 day') AS g(day)
),
working AS (
    SELECT d.absence_id, COUNT(*) AS working_days
    FROM absence_days d
    WHERE EXTRACT(DOW FROM d.day) BETWEEN 1 AND 5
      AND d.day NOT IN (SELECT holiday_on FROM public_holidays)
    GROUP BY d.absence_id
)
SELECT a.absence_id, a.employee_id, COALESCE(w.working_days, 0) AS working_days
FROM absences a
LEFT JOIN working w ON w.absence_id = a.absence_id;
