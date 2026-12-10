-- Measures step 3 from the first assessment on or after the referral day even when it was late, so a referral assessed on day 20 and seen soon after counts as started.
WITH first_assessment AS (
    SELECT r.referral_id, MIN(a.scheduled_at) AS assessed_at
    FROM referrals r
    JOIN appointments a ON a.referral_id = r.referral_id
    WHERE a.visit_type = 'physio_assessment'
      AND a.status = 'completed'
      AND a.scheduled_at::date >= r.referred_on
    GROUP BY r.referral_id
),
started AS (
    SELECT DISTINCT a.referral_id
    FROM first_assessment a
    JOIN appointments s ON s.referral_id = a.referral_id
    WHERE s.visit_type = 'physio_session'
      AND s.status = 'completed'
      AND s.scheduled_at > a.assessed_at
      AND s.scheduled_at::date <= a.assessed_at::date + 28
)
SELECT date_trunc('month', r.referred_on)::date AS referral_month,
       COUNT(*) AS referrals,
       COUNT(*) FILTER (WHERE a.assessed_at::date <= r.referred_on + 14) AS assessed_in_time,
       COUNT(s.referral_id) AS started_in_time,
       ROUND(100.0 * COUNT(s.referral_id) / COUNT(*), 1) AS started_pct
FROM referrals r
LEFT JOIN first_assessment a ON a.referral_id = r.referral_id
LEFT JOIN started s ON s.referral_id = r.referral_id
GROUP BY 1
ORDER BY 1;
