-- Counts note_create and note_share events instead of users, so busy users count many times.
WITH cohort AS (
    SELECT user_id FROM users
    WHERE signed_up_at >= '2024-03-01' AND signed_up_at < '2024-04-01'
),
first_note AS (
    SELECT user_id, MIN(occurred_at) AS first_create
    FROM events WHERE event_type = 'note_create' GROUP BY user_id
),
steps AS (
    SELECT (SELECT COUNT(*) FROM cohort) AS signed_up,
           SUM(CASE WHEN e.event_type = 'note_create' THEN 1 ELSE 0 END) AS created_note,
           SUM(CASE WHEN e.event_type = 'note_share' AND e.occurred_at > f.first_create THEN 1 ELSE 0 END) AS shared_note
    FROM cohort c
    JOIN events e ON e.user_id = c.user_id
    LEFT JOIN first_note f ON f.user_id = c.user_id
)
SELECT signed_up, COALESCE(created_note, 0) AS created_note, COALESCE(shared_note, 0) AS shared_note,
       ROUND(100.0 * created_note / NULLIF(signed_up, 0), 1) AS create_rate_pct,
       ROUND(100.0 * shared_note / NULLIF(created_note, 0), 1) AS share_rate_pct
FROM steps;
