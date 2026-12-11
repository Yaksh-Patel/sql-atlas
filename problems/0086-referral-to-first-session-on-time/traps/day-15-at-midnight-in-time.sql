-- Takes the 14 days as the timestamp from the referral day to day 15: an assessment at 00:00:00 on day 15 still counts as in time.
WITH assessed AS (
    -- Step 2: the earliest completed assessment dated from the referral day to 14 days after it.
    SELECT r.referral_id, MIN(a.scheduled_at) AS assessed_at
    FROM referrals r
    JOIN appointments a ON a.referral_id = r.referral_id
    WHERE a.visit_type = 'physio_assessment'
      AND a.status = 'completed'
      AND a.scheduled_at BETWEEN r.referred_on AND r.referred_on + 15
    GROUP BY r.referral_id
),
started AS (
    -- Step 3: a completed session after that assessment, dated at most 28 days after it.
    SELECT DISTINCT a.referral_id
    FROM assessed a
    JOIN appointments s ON s.referral_id = a.referral_id
    WHERE s.visit_type = 'physio_session'
      AND s.status = 'completed'
      AND s.scheduled_at > a.assessed_at
      AND s.scheduled_at::date <= a.assessed_at::date + 28
)
SELECT date_trunc('month', r.referred_on)::date AS referral_month,
       COUNT(*)              AS referrals,
       COUNT(a.referral_id)  AS assessed_in_time,
       COUNT(s.referral_id)  AS started_in_time,
       ROUND(100.0 * COUNT(s.referral_id) / COUNT(*), 1) AS started_pct
FROM referrals r
LEFT JOIN assessed a ON a.referral_id = r.referral_id
LEFT JOIN started  s ON s.referral_id = r.referral_id
GROUP BY 1
ORDER BY 1;
