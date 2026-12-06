-- Counts calendar days (ends_on - starts_on + 1) and takes off the holidays, but never takes off Saturdays and Sundays.
SELECT a.absence_id,
       a.employee_id,
       (a.ends_on - a.starts_on + 1)
     - (SELECT COUNT(DISTINCT h.holiday_on)
        FROM public_holidays h
        WHERE h.holiday_on BETWEEN a.starts_on AND a.ends_on) AS working_days
FROM absences a;
