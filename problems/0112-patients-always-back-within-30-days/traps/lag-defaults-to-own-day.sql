-- Gives LAG a default of the visit's own day so the first gap is 0 instead of NULL, then drops the count check: a patient with one visit has one gap of 0 and passes.
WITH visits AS (
    SELECT patient_id,
           scheduled_at::date
             - LAG(scheduled_at::date, 1, scheduled_at::date) OVER (PARTITION BY patient_id ORDER BY scheduled_at) AS gap_days
    FROM appointments
    WHERE status = 'completed'
)
SELECT patient_id,
       COUNT(*) AS visits
FROM visits
GROUP BY patient_id
HAVING MAX(gap_days) <= 30;
