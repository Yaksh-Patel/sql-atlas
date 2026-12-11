-- name: Other events with a source
-- checks: Only search events count, even when another event type carries a source key with one of the three entry points.
INSERT INTO events VALUES
    (81, 61, 'search',      'web', '2024-11-04 09:00:00', '{"source": "quick_open", "latencyMs": 310, "resultCount": 5}'),
    (82, 61, 'note_create', 'web', '2024-11-04 09:00:40', '{"source": "quick_open", "words": 0}'),
    (83, 62, 'search',      'ios', '2024-11-04 10:30:00', '{"source": "toolbar", "latencyMs": 1200, "resultCount": 2}'),
    (84, 62, 'app_open',    'ios', '2024-11-04 10:29:00', '{"source": "toolbar", "coldStart": true, "latencyMs": 2310}');
