SELECT a.absence_id,
       a.employee_id,
       (SELECT COUNT(*)
        FROM generate_series(a.starts_on, a.ends_on, interval '1 day') AS g(day)
        WHERE EXTRACT(ISODOW FROM g.day) < 6
          AND NOT EXISTS (
              SELECT 1 FROM public_holidays h WHERE h.holiday_on = g.day::date
          )) AS working_days
FROM absences a;
