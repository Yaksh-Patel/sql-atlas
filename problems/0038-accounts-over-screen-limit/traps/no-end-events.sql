-- Forgets the -1 events: the running total only ever grows, so it counts every play the account has started so far.
WITH events AS (
    SELECT viewer_id, started_at AS at, 1 AS delta
    FROM plays
    WHERE seconds_watched > 0
),
running AS (
    SELECT viewer_id, at,
           SUM(delta) OVER (PARTITION BY viewer_id ORDER BY at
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
