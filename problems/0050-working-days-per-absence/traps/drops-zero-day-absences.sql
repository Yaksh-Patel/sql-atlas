-- Filters the days in WHERE and then groups: an absence with no working days has no rows left, so it vanishes instead of showing 0.
SELECT a.absence_id, a.employee_id, COUNT(*) AS working_days
FROM absences a
CROSS JOIN LATERAL generate_series(a.starts_on, a.ends_on, interval '1 day') AS g(day)
WHERE EXTRACT(ISODOW FROM g.day) < 6
  AND g.day::date NOT IN (SELECT holiday_on FROM public_holidays)
GROUP BY a.absence_id, a.employee_id;
