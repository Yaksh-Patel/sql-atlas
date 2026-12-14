-- Lists every patient with a visit who is NOT IN the list of patients with a gap over 30 days: true, but also true of a patient with one visit, who has no gaps at all.
WITH visits AS (
    SELECT patient_id,
           scheduled_at::date
             - LAG(scheduled_at::date) OVER (PARTITION BY patient_id ORDER BY scheduled_at) AS gap_days
    FROM appointments
    WHERE status = 'completed'
)
SELECT patient_id,
       COUNT(*) AS visits
FROM visits
WHERE patient_id NOT IN (SELECT patient_id FROM visits WHERE gap_days > 30)
GROUP BY patient_id;
