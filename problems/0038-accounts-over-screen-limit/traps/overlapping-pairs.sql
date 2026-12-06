-- Counts, for each play, every other play that overlaps it at any point: two plays that each overlap a long one but not each other are counted as three at once.
WITH timed AS (
    SELECT play_id, viewer_id, started_at,
           started_at + seconds_watched * interval '1 second' AS ended_at
    FROM plays
    WHERE seconds_watched > 0
),
overlapping AS (
    SELECT a.viewer_id, a.started_at AS at, COUNT(*) AS streams
    FROM timed a
    JOIN timed b
      ON b.viewer_id = a.viewer_id
     AND b.started_at < a.ended_at
     AND b.ended_at > a.started_at
    GROUP BY a.play_id, a.viewer_id, a.started_at
),
peaks AS (
    SELECT DISTINCT ON (viewer_id) viewer_id, streams AS peak_streams, at AS first_peak_at
    FROM overlapping
    ORDER BY viewer_id, streams DESC, at
)
SELECT v.viewer_id, v.plan, p.screen_limit, k.peak_streams, k.first_peak_at
FROM peaks k
JOIN viewers v ON v.viewer_id = k.viewer_id
JOIN plans p ON p.plan = v.plan
WHERE k.peak_streams > p.screen_limit
ORDER BY v.viewer_id;
