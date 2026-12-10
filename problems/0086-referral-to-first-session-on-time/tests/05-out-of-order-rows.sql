-- name: Out-of-order rows
-- checks: Assessments dated before the referral and sessions dated before the assessment don't count, and an early stray assessment doesn't move the clock for the real one.
INSERT INTO referrals VALUES
    (44001, 1401, '2025-07-14'),
    (44002, 1402, '2025-07-15'),
    (44003, 1403, '2025-07-21'),
    (44004, 1404, '2025-07-28');

INSERT INTO appointments VALUES
    (5401, 1401, 44001, 'physio_assessment', 'completed', '2025-07-10 10:00:00'),
    (5402, 1401, 44001, 'physio_session',    'completed', '2025-07-17 10:00:00'),
    (5403, 1402, 44002, 'physio_assessment', 'completed', '2025-07-11 10:00:00'),
    (5404, 1402, 44002, 'physio_assessment', 'completed', '2025-07-22 10:00:00'),
    (5405, 1402, 44002, 'physio_session',    'completed', '2025-08-15 10:00:00'),
    (5406, 1403, 44003, 'physio_assessment', 'completed', '2025-07-25 14:00:00'),
    (5407, 1403, 44003, 'physio_session',    'completed', '2025-07-24 14:00:00'),
    (5408, 1404, 44004, 'physio_assessment', 'completed', '2025-08-01 09:00:00'),
    (5409, 1404, 44004, 'physio_session',    'completed', '2025-07-31 09:00:00'),
    (5410, 1404, 44004, 'physio_session',    'completed', '2025-08-20 09:00:00');
