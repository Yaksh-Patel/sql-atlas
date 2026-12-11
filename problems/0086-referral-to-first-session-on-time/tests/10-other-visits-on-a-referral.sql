-- name: Other visit types recorded against a referral
-- checks: A GP check-up booked under a referral is neither its assessment nor a session: only physio_assessment and physio_session count.
INSERT INTO referrals VALUES
    (48001, 1801, '2025-11-03'),
    (48002, 1802, '2025-11-04'),
    (48003, 1803, '2025-11-10');

INSERT INTO appointments VALUES
    (5801, 1801, 48001, 'physio_assessment', 'completed', '2025-11-05 09:00:00'),
    (5802, 1801, 48001, 'gp_checkup',        'completed', '2025-11-12 09:00:00'),
    (5803, 1802, 48002, 'physio_assessment', 'completed', '2025-11-06 10:00:00'),
    (5804, 1802, 48002, 'physio_session',    'completed', '2025-11-13 10:00:00'),
    (5805, 1803, 48003, 'gp_checkup',        'completed', '2025-11-12 11:00:00'),
    (5806, 1803, 48003, 'physio_session',    'completed', '2025-11-19 11:00:00');
