-- name: Empty clinic and unused visit type
-- checks: A newly opened clinic with no appointments at all and a visit type nobody booked still get a row each, with 0, not 1 and not missing.
INSERT INTO clinics VALUES
    (6, 'Northfield',   'Brantley'),
    (7, 'Quarry Lane',  'Brantley'),
    (8, 'Tanner''s Row', 'Kestwick');
INSERT INTO visit_types VALUES
    ('gp_checkup',     'GP check-up',            true),
    ('physio_session', 'Physiotherapy',          true),
    ('child_review',   'Child health review',    true);
INSERT INTO appointments VALUES
    (5201, 1200, 6, 'gp_checkup',     'completed', '2025-03-04 09:30:00'),
    (5202, 1201, 6, 'gp_checkup',     'completed', '2025-03-04 09:45:00'),
    (5203, 1202, 6, 'gp_checkup',     'completed', '2025-03-11 16:00:00'),
    (5204, 1203, 6, 'physio_session', 'completed', '2025-03-06 11:30:00'),
    (5205, 1204, 7, 'physio_session', 'completed', '2025-03-13 08:00:00'),
    (5206, 1205, 7, 'physio_session', 'completed', '2025-03-20 08:00:00'),
    (5207, 1206, 7, 'gp_checkup',     'completed', '2025-03-27 17:15:00');
