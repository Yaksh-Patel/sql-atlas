-- Takes the day part of the gap between timestamps and drops the hours: 19:30 on 1 March to 07:15 on 1 April reads as 30 days, though it is 31 calendar days.
WITH visits AS (
    SELECT patient_id,
           EXTRACT(DAY FROM scheduled_at
             - LAG(scheduled_at) OVER (PARTITION BY patient_id ORDER BY scheduled_at)) AS gap_days
    FROM appointments
    WHERE status = 'completed'
)
SELECT patient_id,
       COUNT(*) AS visits
FROM visits
GROUP BY patient_id
HAVING COUNT(*) >= 2
   AND MAX(gap_days) <= 30;
