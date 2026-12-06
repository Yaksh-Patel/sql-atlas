-- At each start, counts the plays that started strictly earlier plus the play itself, so plays started at the same instant never see each other.
WITH timed AS (
    SELECT play_id, viewer_id, started_at,
           started_at + seconds_watched * interval '1 second' AS ended_at
    FROM plays
    WHERE seconds_watched > 0
),
at_each_start AS (
    SELECT s.viewer_id, s.started_at AS at,
           1 + COUNT(o.play_id) AS streams
    FROM timed s
    LEFT JOIN timed o
      ON o.viewer_id = s.viewer_id
     AND o.started_at < s.started_at
     AND o.ended_at > s.started_at
    GROUP BY s.play_id, s.viewer_id, s.started_at
),
peaks AS (
    SELECT DISTINCT ON (viewer_id) viewer_id, streams AS peak_streams, at AS first_peak_at
    FROM at_each_start
    ORDER BY viewer_id, streams DESC, at
)
SELECT v.viewer_id, v.plan, p.screen_limit, k.peak_streams, k.first_peak_at
FROM peaks k
JOIN viewers v ON v.viewer_id = k.viewer_id
JOIN plans p ON p.plan = v.plan
WHERE k.peak_streams > p.screen_limit
ORDER BY v.viewer_id;
