-- name: Edges of the report and of a week
-- checks: Visits on Sunday 5 January and Monday 31 March are outside; Monday 6 January at 00:00 and Sunday 30 March at 23:45 are inside. A Sunday belongs to the week of the Monday before it.
INSERT INTO appointments VALUES
    (6416, 1501, 103, 'completed', '2025-01-05 23:45:00'),
    (6425, 1502, 104, 'completed', '2025-01-06 00:00:00'),
    (6410, 1503, 105, 'completed', '2025-01-12 23:45:00'),
    (6413, 1504, 106, 'completed', '2025-01-13 00:00:00'),
    (6401, 1505, 100, 'completed', '2025-03-30 00:00:00'),
    (6407, 1506, 101, 'completed', '2025-03-30 23:45:00'),
    (6419, 1507, 102, 'completed', '2025-03-31 00:00:00'),
    (6422, 1508, 103, 'completed', '2025-03-24 00:00:00'),
    (6404, 1501, 103, 'completed', '2025-03-30 12:00:00'),
    (6428, 1507, 102, 'completed', '2025-04-15 09:00:00');
