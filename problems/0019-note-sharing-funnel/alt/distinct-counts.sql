-- Join the first-note time onto every event, then count distinct users per step with CASE.
WITH cohort AS (
    SELECT user_id
    FROM users
    WHERE signed_up_at >= '2024-03-01' AND signed_up_at < '2024-04-01'
),
first_note AS (
    SELECT e.user_id, MIN(e.occurred_at) AS first_create
    FROM events e
    JOIN cohort c ON c.user_id = e.user_id
    WHERE e.event_type = 'note_create'
    GROUP BY e.user_id
),
counts AS (
    SELECT (SELECT COUNT(*) FROM cohort) AS signed_up,
           (SELECT COUNT(*) FROM first_note) AS created_note,
           (SELECT COUNT(DISTINCT CASE WHEN e.event_type = 'note_share'
                                        AND e.occurred_at > f.first_create THEN e.user_id END)
            FROM first_note f
            JOIN events e ON e.user_id = f.user_id) AS shared_note
)
SELECT signed_up, created_note, shared_note,
       ROUND(100.0 * created_note / NULLIF(signed_up, 0), 1) AS create_rate_pct,
       ROUND(100.0 * shared_note / NULLIF(created_note, 0), 1) AS share_rate_pct
FROM counts;
