-- name: Midnight at each end of March
-- checks: A visit at exactly 00:00 on 1 March counts; one at exactly 00:00 on 1 April does not.
INSERT INTO clinics VALUES
    (4, 'Riverside', 'Kestwick');
INSERT INTO visit_types VALUES
    ('gp_checkup',     'GP check-up',   true),
    ('physio_session', 'Physiotherapy', true);
INSERT INTO appointments VALUES
    (5601, 1600, 4, 'gp_checkup',     'completed', '2025-03-01 00:00:00'),
    (5602, 1601, 4, 'gp_checkup',     'completed', '2025-04-01 00:00:00'),
    (5603, 1602, 4, 'physio_session', 'completed', '2025-03-15 10:00:00');
