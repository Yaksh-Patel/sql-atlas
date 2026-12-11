-- name: A latency of 0
-- checks: A search that took 0 ms (as a number or as the string "0") is timed and not slow; only JSON null or a missing key means not timed.
INSERT INTO events VALUES
    (71, 51, 'search', 'web',     '2024-10-07 09:00:00', '{"source": "toolbar", "latencyMs": 0, "resultCount": 3}'),
    (72, 51, 'search', 'web',     '2024-10-07 09:00:20', '{"source": "toolbar", "latencyMs": "0", "resultCount": 3}'),
    (73, 52, 'search', 'ios',     '2024-10-07 10:15:00', '{"source": "toolbar", "latencyMs": null, "resultCount": 0}'),
    (74, 52, 'search', 'ios',     '2024-10-07 10:16:30', '{"source": "quick_open", "latencyMs": 0, "resultCount": 1}'),
    (75, 53, 'search', 'android', '2024-10-07 11:40:00', '{"source": "quick_open", "latencyMs": 1000, "resultCount": 8}');
