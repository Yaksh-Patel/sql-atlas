WITH timed AS (
    -- NULL durations have no known end and 0-second plays never run: leave both out.
    SELECT viewer_id, started_at,
           started_at + seconds_watched * interval '1 second' AS ended_at
    FROM plays
    WHERE seconds_watched > 0
),
events AS (
    SELECT viewer_id, started_at AS at, 1 AS delta FROM timed
    UNION ALL
    SELECT viewer_id, ended_at, -1 FROM timed
),
running AS (
    -- At equal instants the -1s sort first, so a play ending as another starts never overlaps it.
    SELECT viewer_id, at,
           SUM(delta) OVER (PARTITION BY viewer_id ORDER BY at, delta
                            ROWS UNBOUNDED PRECEDING) AS streams
    FROM events
),
peaks AS (
    SELECT DISTINCT ON (viewer_id) viewer_id, streams AS peak_streams, at AS first_peak_at
    FROM running
    ORDER BY viewer_id, streams DESC, at
)
SELECT v.viewer_id, v.plan, p.screen_limit, k.peak_streams, k.first_peak_at
FROM peaks k
JOIN viewers v ON v.viewer_id = k.viewer_id
JOIN plans p ON p.plan = v.plan
WHERE k.peak_streams > p.screen_limit
ORDER BY v.viewer_id;
