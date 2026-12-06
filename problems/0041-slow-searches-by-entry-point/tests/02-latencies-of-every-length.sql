-- name: Latencies of every length
-- checks: Two-, three-, four- and five-digit latencies are compared as numbers: 87 and 950 are fast, 1200 and 12500 are slow.
INSERT INTO events VALUES
    (21, 11, 'search', 'web',     '2024-06-03 09:00:00', '{"source": "toolbar", "latencyMs": 87, "resultCount": 4}'),
    (22, 11, 'search', 'web',     '2024-06-03 09:01:30', '{"source": "toolbar", "latencyMs": 950, "resultCount": 2}'),
    (23, 12, 'search', 'ios',     '2024-06-03 10:12:00', '{"source": "toolbar", "latencyMs": 12500, "resultCount": 0}'),
    (24, 12, 'search', 'ios',     '2024-06-03 10:14:45', '{"source": "command_bar", "latencyMs": 640, "resultCount": 5}'),
    (25, 13, 'search', 'android', '2024-06-03 11:20:00', '{"source": "command_bar", "latencyMs": 1200, "resultCount": 1}'),
    (26, 13, 'search', 'android', '2024-06-03 11:22:10', '{"source": "command_bar", "latencyMs": 300, "resultCount": 8}'),
    (27, 14, 'search', 'web',     '2024-06-03 12:05:00', '{"source": "quick_open", "latencyMs": 45, "resultCount": 3}'),
    (28, 14, 'search', 'web',     '2024-06-03 12:06:20', '{"source": "quick_open", "latencyMs": 2000, "resultCount": 1}');
