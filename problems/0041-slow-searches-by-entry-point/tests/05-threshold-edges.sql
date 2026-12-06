-- name: Threshold edges
-- checks: 1000 ms exactly is slow (the threshold is >= 1000); 999 is not, and neither is 100.
INSERT INTO events VALUES
    (51, 41, 'search', 'web', '2024-09-02 14:00:00', '{"source": "command_bar", "latencyMs": 999, "resultCount": 4}'),
    (52, 41, 'search', 'web', '2024-09-02 14:01:00', '{"source": "command_bar", "latencyMs": 1000, "resultCount": 4}'),
    (53, 42, 'search', 'ios', '2024-09-02 15:10:00', '{"source": "command_bar", "latencyMs": 1001, "resultCount": 2}'),
    (54, 42, 'search', 'ios', '2024-09-02 15:12:00', '{"source": "toolbar", "latencyMs": 100, "resultCount": 9}'),
    (55, 43, 'search', 'web', '2024-09-02 16:20:00', '{"source": "toolbar", "latencyMs": "1000", "resultCount": 0}');
