-- Counts the weekdays, then subtracts every holiday in the range, including ones on a Saturday or Sunday that were never weekdays to begin with.
SELECT a.absence_id,
       a.employee_id,
       (SELECT COUNT(*)
        FROM generate_series(a.starts_on, a.ends_on, interval '1 day') AS g(day)
        WHERE EXTRACT(ISODOW FROM g.day) < 6)
     - (SELECT COUNT(DISTINCT h.holiday_on)
        FROM public_holidays h
        WHERE h.holiday_on BETWEEN a.starts_on AND a.ends_on) AS working_days
FROM absences a;
