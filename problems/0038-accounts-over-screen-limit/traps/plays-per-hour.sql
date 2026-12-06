-- Counts plays started in the same clock hour instead of plays running at the same moment.
WITH per_hour AS (
    SELECT viewer_id, date_trunc('hour', started_at) AS at, COUNT(*) AS streams
    FROM plays
    WHERE seconds_watched > 0
    GROUP BY viewer_id, date_trunc('hour', started_at)
),
peaks AS (
    SELECT DISTINCT ON (viewer_id) viewer_id, streams AS peak_streams, at AS first_peak_at
    FROM per_hour
    ORDER BY viewer_id, streams DESC, at
)
SELECT v.viewer_id, v.plan, p.screen_limit, k.peak_streams, k.first_peak_at
FROM peaks k
JOIN viewers v ON v.viewer_id = k.viewer_id
JOIN plans p ON p.plan = v.plan
WHERE k.peak_streams > p.screen_limit
ORDER BY v.viewer_id;
