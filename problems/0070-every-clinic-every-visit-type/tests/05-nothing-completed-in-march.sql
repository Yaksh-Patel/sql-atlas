-- name: Nothing completed in March
-- checks: Every March appointment was cancelled, a no-show or still scheduled, and the completed ones fall in February or April, so every cell of the grid is 0.
INSERT INTO clinics VALUES
    (3, 'Millbrook', 'Hollins Cross'),
    (9, 'Westmoor',  'Hollins Cross');
INSERT INTO visit_types VALUES
    ('gp_checkup',     'GP check-up',   true),
    ('physio_session', 'Physiotherapy', true),
    ('sports_massage', 'Sports massage', false);
INSERT INTO appointments VALUES
    (5401, 1400, 3, 'gp_checkup',     'cancelled', '2025-03-10 09:00:00'),
    (5402, 1401, 3, 'gp_checkup',     'no_show',   '2025-03-10 09:15:00'),
    (5403, 1402, 3, 'physio_session', 'scheduled', '2025-03-31 19:00:00'),
    (5404, 1403, 3, 'physio_session', 'completed', '2025-02-14 11:00:00'),
    (5405, 1404, 9, 'gp_checkup',     'completed', '2025-04-02 10:30:00'),
    (5406, 1405, 9, 'gp_checkup',     'cancelled', '2025-03-19 13:00:00'),
    (5407, 1406, 9, 'physio_session', 'no_show',   '2025-03-26 08:45:00'),
    (5408, 1407, 9, 'sports_massage', 'cancelled', '2025-03-03 17:30:00');
