-- Self-joins at each start, but only against plays started on the same calendar day: a play running from before midnight is not seen.
WITH timed AS (SELECT play_id, viewer_id, started_at, started_at + seconds_watched * interval '1 second' AS ended_at FROM plays WHERE seconds_watched > 0),
at_each_start AS (SELECT s.viewer_id, s.started_at AS at, COUNT(*) AS streams FROM timed s JOIN timed o ON o.viewer_id = s.viewer_id AND o.started_at::date = s.started_at::date AND o.started_at <= s.started_at AND o.ended_at > s.started_at GROUP BY s.play_id, s.viewer_id, s.started_at),
ranked AS (SELECT viewer_id, at, streams, RANK() OVER (PARTITION BY viewer_id ORDER BY streams DESC, at) AS r FROM at_each_start)
SELECT DISTINCT v.viewer_id, v.plan, p.screen_limit, k.streams AS peak_streams, k.at AS first_peak_at
FROM ranked k JOIN viewers v ON v.viewer_id = k.viewer_id JOIN plans p ON p.plan = v.plan WHERE k.r = 1 AND k.streams > p.screen_limit ORDER BY v.viewer_id;
