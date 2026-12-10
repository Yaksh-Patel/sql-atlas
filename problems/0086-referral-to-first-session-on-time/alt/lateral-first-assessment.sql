-- Finds each referral's assessment with LEFT JOIN LATERAL (ORDER BY scheduled_at LIMIT 1) and tests for a session with EXISTS.
WITH per_referral AS (
    SELECT r.referral_id,
           r.referred_on,
           fa.scheduled_at AS assessed_at,
           EXISTS (SELECT 1
                   FROM appointments s
                   WHERE s.referral_id = r.referral_id
                     AND s.visit_type = 'physio_session'
                     AND s.status = 'completed'
                     AND s.scheduled_at > fa.scheduled_at
                     AND s.scheduled_at::date <= fa.scheduled_at::date + 28) AS started
    FROM referrals r
    LEFT JOIN LATERAL (
        SELECT a.scheduled_at
        FROM appointments a
        WHERE a.referral_id = r.referral_id
          AND a.visit_type = 'physio_assessment'
          AND a.status = 'completed'
          AND a.scheduled_at >= r.referred_on
          AND a.scheduled_at < r.referred_on + 15
        ORDER BY a.scheduled_at
        LIMIT 1
    ) fa ON true
)
SELECT date_trunc('month', referred_on)::date AS referral_month,
       COUNT(*) AS referrals,
       COUNT(assessed_at) AS assessed_in_time,
       COUNT(*) FILTER (WHERE started) AS started_in_time,
       ROUND(100.0 * COUNT(*) FILTER (WHERE started) / COUNT(*), 1) AS started_pct
FROM per_referral
GROUP BY 1
ORDER BY 1;
