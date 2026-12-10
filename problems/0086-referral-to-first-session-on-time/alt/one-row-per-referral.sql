-- Builds one row per referral with a filtered MIN for the assessment, then a LEFT JOIN to the sessions and BOOL_OR for step 3.
WITH first_assessment AS (
    SELECT r.referral_id,
           r.referred_on,
           MIN(a.scheduled_at) FILTER (
               WHERE a.visit_type = 'physio_assessment'
                 AND a.status = 'completed'
                 AND a.scheduled_at::date >= r.referred_on
                 AND a.scheduled_at::date - r.referred_on <= 14
           ) AS assessed_at
    FROM referrals r
    LEFT JOIN appointments a ON a.referral_id = r.referral_id
    GROUP BY r.referral_id, r.referred_on
),
flags AS (
    SELECT f.referral_id,
           f.referred_on,
           f.assessed_at IS NOT NULL AS assessed,
           COALESCE(BOOL_OR(s.appointment_id IS NOT NULL), false) AS started
    FROM first_assessment f
    LEFT JOIN appointments s
           ON s.referral_id = f.referral_id
          AND s.visit_type = 'physio_session'
          AND s.status = 'completed'
          AND s.scheduled_at > f.assessed_at
          AND s.scheduled_at::date - f.assessed_at::date <= 28
    GROUP BY f.referral_id, f.referred_on, f.assessed_at
)
SELECT date_trunc('month', referred_on)::date AS referral_month,
       COUNT(*) AS referrals,
       COUNT(*) FILTER (WHERE assessed) AS assessed_in_time,
       COUNT(*) FILTER (WHERE started) AS started_in_time,
       ROUND(100.0 * COUNT(*) FILTER (WHERE started) / COUNT(*), 1) AS started_pct
FROM flags
GROUP BY 1
ORDER BY 1;
