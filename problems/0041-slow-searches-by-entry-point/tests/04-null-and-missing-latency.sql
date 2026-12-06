-- name: JSON null and missing latency
-- checks: "latencyMs": null and no latencyMs key both mean not timed; such searches still count in searches, and a source with no timed search still gets a row.
INSERT INTO events VALUES
    (41, 31, 'search', 'android', '2024-08-12 07:15:00', '{"source": "toolbar", "latencyMs": null, "resultCount": 0}'),
    (42, 31, 'search', 'android', '2024-08-12 07:16:40', '{"source": "toolbar", "latencyMs": null, "resultCount": 2}'),
    (43, 32, 'search', 'ios',     '2024-08-12 08:00:00', '{"source": "toolbar", "latencyMs": 1500, "resultCount": 4}'),
    (44, 32, 'search', 'ios',     '2024-08-12 08:03:00', '{"source": "toolbar", "resultCount": 1}'),
    (45, 33, 'search', 'android', '2024-08-12 09:30:00', '{"source": "command_bar", "resultCount": 3}'),
    (46, 33, 'search', 'android', '2024-08-12 09:31:00', '{"source": "command_bar", "latencyMs": null, "resultCount": 0}'),
    (47, 34, 'search', 'web',     '2024-08-12 10:45:00', '{"source": "quick_open", "latencyMs": 200, "resultCount": 7}');
