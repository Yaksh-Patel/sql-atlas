-- Counts the weekdays, then subtracts the distinct holiday dates that fall on a weekday inside the absence.
SELECT a.absence_id,
       a.employee_id,
       (SELECT COUNT(*)
        FROM generate_series(a.starts_on, a.ends_on, interval '1 day') AS g(day)
        WHERE EXTRACT(ISODOW FROM g.day) < 6)
     - (SELECT COUNT(DISTINCT h.holiday_on)
        FROM public_holidays h
        WHERE h.holiday_on BETWEEN a.starts_on AND a.ends_on
          AND EXTRACT(ISODOW FROM h.holiday_on) < 6) AS working_days
FROM absences a;
