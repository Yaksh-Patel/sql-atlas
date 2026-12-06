-- Net change per instant, then a running total over the instants: equal timestamps collapse into one step, so ends and starts at the same moment cancel before anything is counted.
WITH timed AS (
    SELECT viewer_id, started_at,
           started_at + seconds_watched * interval '1 second' AS ended_at
    FROM plays
    WHERE seconds_watched > 0
),
changes AS (
    SELECT viewer_id, at, SUM(delta) AS net
    FROM (
        SELECT viewer_id, started_at AS at, 1 AS delta FROM timed
        UNION ALL
        SELECT viewer_id, ended_at, -1 FROM timed
    ) e
    GROUP BY viewer_id, at
),
running AS (
    SELECT viewer_id, at,
           SUM(net) OVER (PARTITION BY viewer_id ORDER BY at) AS streams
    FROM changes
),
peaks AS (
    SELECT viewer_id, MAX(streams) AS peak_streams
    FROM running
    GROUP BY viewer_id
)
SELECT v.viewer_id, v.plan, p.screen_limit, k.peak_streams,
       (SELECT MIN(r.at) FROM running r
        WHERE r.viewer_id = k.viewer_id AND r.streams = k.peak_streams) AS first_peak_at
FROM peaks k
JOIN viewers v ON v.viewer_id = k.viewer_id
JOIN plans p ON p.plan = v.plan
WHERE k.peak_streams > p.screen_limit
ORDER BY v.viewer_id;
