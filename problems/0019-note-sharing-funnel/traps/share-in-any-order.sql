-- Counts anyone who created a note and shared one, without checking the share came after the first note.
WITH cohort AS (
    SELECT user_id FROM users
    WHERE signed_up_at >= '2024-03-01' AND signed_up_at < '2024-04-01'
),
per_user AS (
    SELECT c.user_id,
           MAX(CASE WHEN e.event_type = 'note_create' THEN 1 ELSE 0 END) AS created,
           MAX(CASE WHEN e.event_type = 'note_share'  THEN 1 ELSE 0 END) AS shared
    FROM cohort c LEFT JOIN events e ON e.user_id = c.user_id
    GROUP BY c.user_id
),
steps AS (
    SELECT COUNT(*) AS signed_up,
           SUM(created) AS created_note,
           SUM(CASE WHEN created = 1 AND shared = 1 THEN 1 ELSE 0 END) AS shared_note
    FROM per_user
)
SELECT signed_up, created_note, shared_note,
       ROUND(100.0 * created_note / NULLIF(signed_up, 0), 1) AS create_rate_pct,
       ROUND(100.0 * shared_note / NULLIF(created_note, 0), 1) AS share_rate_pct
FROM steps;
