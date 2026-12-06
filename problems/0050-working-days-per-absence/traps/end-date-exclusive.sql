-- Stops the series the day before ends_on, as if the last day were not part of the absence: one working day short, and a single-day absence counts 0.
SELECT a.absence_id,
       a.employee_id,
       (SELECT COUNT(*)
        FROM generate_series(a.starts_on, a.ends_on - 1, interval '1 day') AS g(day)
        WHERE EXTRACT(ISODOW FROM g.day) < 6
          AND NOT EXISTS (
              SELECT 1 FROM public_holidays h WHERE h.holiday_on = g.day::date
          )) AS working_days
FROM absences a;
