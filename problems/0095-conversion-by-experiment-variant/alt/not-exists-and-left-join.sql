-- Rules out mixed users with NOT EXISTS (no exposure to another variant), LEFT JOINs the purchases made at or after any of the user's exposures, and counts distinct users on both sides.
SELECT x.variant,
       COUNT(DISTINCT x.user_id) AS users,
       COUNT(DISTINCT p.user_id) AS converted,
       ROUND(100.0 * COUNT(DISTINCT p.user_id) / COUNT(DISTINCT x.user_id), 1) AS conversion_pct
FROM experiment_exposures x
LEFT JOIN events p
       ON p.user_id = x.user_id
      AND p.event_type = 'upgrade_purchase'
      AND p.occurred_at >= x.exposed_at
WHERE x.experiment = 'upgrade_page_annual'
  AND NOT EXISTS (SELECT 1
                  FROM experiment_exposures o
                  WHERE o.experiment = x.experiment
                    AND o.user_id = x.user_id
                    AND o.variant <> x.variant)
GROUP BY x.variant
ORDER BY x.variant;
