-- name: Sample
-- checks: The example from the statement: busy cells, a cell with only a no-show, a cell with only a February visit, cancelled and April appointments, and a withdrawn visit type that still had March visits.
INSERT INTO clinics VALUES
    (1, 'Harbourside', 'Kestwick'),
    (2, 'Eastgate',    'Kestwick'),
    (3, 'Millbrook',   'Hollins Cross');
INSERT INTO visit_types VALUES
    ('gp_checkup',     'GP check-up',      true),
    ('physio_session', 'Physiotherapy',    true),
    ('dental_checkup', 'Dental check-up',  true),
    ('dental_hygiene', 'Dental hygiene',   true),
    ('sports_massage', 'Sports massage',   false);
INSERT INTO appointments VALUES
    (5001, 1000, 1, 'gp_checkup',     'completed', '2025-03-03 09:00:00'),
    (5002, 1001, 1, 'gp_checkup',     'completed', '2025-03-12 14:30:00'),
    (5003, 1002, 1, 'physio_session', 'completed', '2025-03-05 10:15:00'),
    (5004, 1003, 1, 'dental_checkup', 'no_show',   '2025-03-18 11:00:00'),
    (5005, 1004, 1, 'sports_massage', 'completed', '2025-03-20 16:00:00'),
    (5006, 1005, 2, 'gp_checkup',     'completed', '2025-03-07 08:45:00'),
    (5007, 1006, 2, 'gp_checkup',     'cancelled', '2025-03-07 09:00:00'),
    (5008, 1007, 2, 'dental_hygiene', 'completed', '2025-03-25 13:30:00'),
    (5009, 1008, 2, 'dental_hygiene', 'completed', '2025-03-31 18:45:00'),
    (5010, 1009, 2, 'dental_hygiene', 'completed', '2025-04-01 09:00:00'),
    (5011, 1010, 2, 'physio_session', 'completed', '2025-02-27 15:00:00'),
    (5012, 1011, 3, 'dental_checkup', 'completed', '2025-03-10 10:00:00'),
    (5013, 1012, 3, 'dental_checkup', 'completed', '2025-03-14 11:45:00'),
    (5014, 1013, 3, 'dental_checkup', 'scheduled', '2025-04-08 09:30:00'),
    (5015, 1014, 3, 'gp_checkup',     'no_show',   '2025-03-21 15:15:00'),
    (5016, 1002, 1, 'physio_session', 'completed', '2025-03-19 10:15:00'),
    (5017, 1015, 3, 'sports_massage', 'completed', '2025-03-04 17:00:00');
