-- name: Numbers stored as JSON strings
-- checks: An old web build sends "latencyMs" as a JSON string ("1450"); it still counts as that number of milliseconds.
INSERT INTO events VALUES
    (31, 21, 'search', 'web', '2024-07-08 08:30:00', '{"source": "quick_open", "latencyMs": "1450", "resultCount": 2}'),
    (32, 21, 'search', 'web', '2024-07-08 08:31:15', '{"source": "quick_open", "latencyMs": "2100", "resultCount": 0}'),
    (33, 22, 'search', 'web', '2024-07-08 09:40:00', '{"source": "quick_open", "latencyMs": 1300, "resultCount": 5}'),
    (34, 22, 'search', 'web', '2024-07-08 09:42:30', '{"source": "toolbar", "latencyMs": "99", "resultCount": 3}'),
    (35, 23, 'search', 'ios', '2024-07-08 11:00:00', '{"source": "toolbar", "latencyMs": 1010, "resultCount": 6}'),
    (36, 23, 'search', 'web', '2024-07-08 11:02:00', '{"source": "toolbar", "latencyMs": "3075", "resultCount": 1}');
