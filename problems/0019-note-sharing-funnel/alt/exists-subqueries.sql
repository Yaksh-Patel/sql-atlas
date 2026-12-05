-- Flag each cohort user with EXISTS checks: any note at all, and a share later than their first note.
WITH cohort AS (
    SELECT user_id
    FROM users
    WHERE signed_up_at::date BETWEEN '2024-03-01' AND '2024-03-31'
),
first_note AS (
    SELECT user_id, MIN(occurred_at) AS first_create
    FROM events
    WHERE event_type = 'note_create'
    GROUP BY user_id
),
flags AS (
    SELECT c.user_id,
           f.first_create IS NOT NULL AS created,
           EXISTS (SELECT 1 FROM events s
                   WHERE s.user_id = c.user_id
                     AND s.event_type = 'note_share'
                     AND s.occurred_at > f.first_create) AS shared
    FROM cohort c
    LEFT JOIN first_note f ON f.user_id = c.user_id
)
SELECT COUNT(*) AS signed_up,
       COUNT(*) FILTER (WHERE created) AS created_note,
       COUNT(*) FILTER (WHERE shared) AS shared_note,
       ROUND(100.0 * COUNT(*) FILTER (WHERE created) / NULLIF(COUNT(*), 0), 1) AS create_rate_pct,
       ROUND(100.0 * COUNT(*) FILTER (WHERE shared)
             / NULLIF(COUNT(*) FILTER (WHERE created), 0), 1) AS share_rate_pct
FROM flags;
