-- name: Steps on the same day
-- checks: An assessment on the referral day and a session later that day count; a session earlier on the assessment's day doesn't, as it came before the assessment, and nor does a session at the very same moment as the assessment.
INSERT INTO referrals VALUES
    (47001, 1701, '2025-10-13'),
    (47002, 1702, '2025-10-14'),
    (47003, 1703, '2025-10-20'),
    (47004, 1704, '2025-10-27'),
    (47005, 1705, '2025-10-21');

INSERT INTO appointments VALUES
    (5701, 1701, 47001, 'physio_assessment', 'completed', '2025-10-13 09:00:00'),
    (5702, 1701, 47001, 'physio_session',    'completed', '2025-10-13 10:00:00'),
    (5703, 1702, 47002, 'physio_session',    'completed', '2025-10-20 08:00:00'),
    (5704, 1702, 47002, 'physio_assessment', 'completed', '2025-10-20 09:00:00'),
    (5705, 1703, 47003, 'physio_assessment', 'completed', '2025-10-24 14:00:00'),
    (5706, 1703, 47003, 'physio_session',    'completed', '2025-10-24 14:45:00'),
    (5707, 1704, NULL,  'gp_checkup',        'completed', '2025-10-28 11:00:00'),
    (5708, 1705, 47005, 'physio_assessment', 'completed', '2025-10-23 11:00:00'),
    (5709, 1705, 47005, 'physio_session',    'completed', '2025-10-23 11:00:00');
