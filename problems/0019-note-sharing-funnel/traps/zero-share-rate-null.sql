-- Puts NULLIF on the numerator too, so the share rate is NULL instead of 0.0 when note writers exist but nobody shared.
WITH cohort AS (
    SELECT user_id FROM users WHERE signed_up_at >= '2024-03-01' AND signed_up_at < '2024-04-01'
),
per_user AS (
    SELECT c.user_id,
           MIN(CASE WHEN e.event_type = 'note_create' THEN e.occurred_at END) AS first_create,
           MAX(CASE WHEN e.event_type = 'note_share' THEN e.occurred_at END) AS last_share
    FROM cohort c LEFT JOIN events e ON e.user_id = c.user_id 
    GROUP BY c.user_id
),
steps AS (
    SELECT COUNT(*) AS signed_up, COUNT(first_create) AS created_note,
           COUNT(CASE WHEN last_share > first_create THEN 1 END) AS shared_note
    FROM per_user
)
SELECT signed_up, created_note, shared_note,
       ROUND(100.0 * created_note / NULLIF(signed_up, 0), 1) AS create_rate_pct,
       ROUND(100.0 * NULLIF(shared_note, 0) / NULLIF(created_note, 0), 1) AS share_rate_pct
FROM steps;
