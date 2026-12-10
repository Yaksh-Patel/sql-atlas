-- Counts distinct patients at every step instead of referrals, so a patient referred twice in a month counts once.
WITH assessed AS (
    SELECT r.referral_id, MIN(a.scheduled_at) AS assessed_at
    FROM referrals r
    JOIN appointments a ON a.referral_id = r.referral_id
    WHERE a.visit_type = 'physio_assessment'
      AND a.status = 'completed'
      AND a.scheduled_at::date BETWEEN r.referred_on AND r.referred_on + 14
    GROUP BY r.referral_id
),
started AS (
    SELECT DISTINCT a.referral_id
    FROM assessed a
    JOIN appointments s ON s.referral_id = a.referral_id
    WHERE s.visit_type = 'physio_session'
      AND s.status = 'completed'
      AND s.scheduled_at > a.assessed_at
      AND s.scheduled_at::date <= a.assessed_at::date + 28
)
SELECT date_trunc('month', r.referred_on)::date AS referral_month,
       COUNT(DISTINCT r.patient_id) AS referrals,
       COUNT(DISTINCT CASE WHEN a.referral_id IS NOT NULL THEN r.patient_id END) AS assessed_in_time,
       COUNT(DISTINCT CASE WHEN s.referral_id IS NOT NULL THEN r.patient_id END) AS started_in_time,
       ROUND(100.0 * COUNT(DISTINCT CASE WHEN s.referral_id IS NOT NULL THEN r.patient_id END)
             / COUNT(DISTINCT r.patient_id), 1) AS started_pct
FROM referrals r
LEFT JOIN assessed a ON a.referral_id = r.referral_id
LEFT JOIN started  s ON s.referral_id = r.referral_id
GROUP BY 1
ORDER BY 1;
