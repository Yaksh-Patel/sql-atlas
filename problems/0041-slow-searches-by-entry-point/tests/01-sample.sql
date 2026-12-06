-- name: Sample
-- checks: The example from the statement: other event types, a latency of 960, one stored as a JSON string, one JSON null and one missing.
INSERT INTO events VALUES
    (1,  1, 'app_open',    'ios',     '2024-05-06 08:01:10', '{"coldStart": true, "latencyMs": 2310}'),
    (2,  1, 'search',      'ios',     '2024-05-06 08:02:03', '{"source": "toolbar", "latencyMs": 420, "resultCount": 6}'),
    (3,  2, 'search',      'web',     '2024-05-06 09:15:40', '{"source": "command_bar", "latencyMs": 1180, "resultCount": 2}'),
    (4,  2, 'note_create', 'web',     '2024-05-06 09:17:00', '{"words": 0, "template": "meeting"}'),
    (5,  3, 'search',      'android', '2024-05-06 10:30:12', '{"source": "toolbar", "latencyMs": 960, "resultCount": 0}'),
    (6,  3, 'search',      'android', '2024-05-06 10:31:05', '{"source": "toolbar", "latencyMs": null, "resultCount": 0}'),
    (7,  4, 'search',      'web',     '2024-05-06 11:02:44', '{"source": "quick_open", "latencyMs": "1450", "resultCount": 1}'),
    (8,  4, 'search',      'web',     '2024-05-06 11:04:09', '{"source": "quick_open", "latencyMs": 85, "resultCount": 3}'),
    (9,  5, 'app_open',    'ios',     '2024-05-06 12:19:58', '{"coldStart": false, "latencyMs": 640}'),
    (10, 5, 'search',      'ios',     '2024-05-06 12:20:31', '{"source": "toolbar", "resultCount": 4}'),
    (11, 6, 'search',      'web',     '2024-05-06 13:45:00', '{"source": "command_bar", "latencyMs": 1000, "resultCount": 12}'),
    (12, 6, 'search',      'web',     '2024-05-06 13:47:21', '{"source": "command_bar", "latencyMs": 310, "resultCount": 7}'),
    (13, 7, 'note_share',  'android', '2024-05-06 14:05:00', '{"channel": "link"}'),
    (14, 2, 'search',      'web',     '2024-05-06 15:10:10', '{"source": "toolbar", "latencyMs": 2750, "resultCount": 9}');
