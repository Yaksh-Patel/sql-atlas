-- name: Patients referred more than once
-- checks: Two patients with two and three referrals in the same month, each referral with its own appointments: every referral counts at every step, not every patient.
INSERT INTO referrals VALUES
    (41001, 1101, '2025-04-02'),
    (41002, 1101, '2025-04-22'),
    (41003, 1102, '2025-04-07'),
    (41004, 1102, '2025-04-08'),
    (41005, 1102, '2025-04-25'),
    (41006, 1103, '2025-05-05');

INSERT INTO appointments VALUES
    (5101, 1101, 41001, 'physio_assessment', 'completed', '2025-04-04 09:00:00'),
    (5102, 1101, 41001, 'physio_session',    'completed', '2025-04-11 09:00:00'),
    (5103, 1101, 41002, 'physio_assessment', 'completed', '2025-04-29 14:00:00'),
    (5104, 1101, 41002, 'physio_session',    'completed', '2025-05-06 14:00:00'),
    (5105, 1102, 41003, 'physio_assessment', 'completed', '2025-04-09 10:15:00'),
    (5106, 1102, 41004, 'physio_assessment', 'completed', '2025-04-10 10:15:00'),
    (5107, 1102, 41004, 'physio_session',    'completed', '2025-04-17 10:15:00'),
    (5108, 1103, 41006, 'physio_assessment', 'completed', '2025-05-07 15:30:00'),
    (5109, 1103, 41006, 'physio_session',    'completed', '2025-05-20 15:30:00');
