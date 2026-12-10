-- name: Late assessments
-- checks: Referrals assessed after day 14 and seen for a session within days of it: a referral that missed step 2 can't reach step 3; a month where nobody started shows 0.0.
INSERT INTO referrals VALUES
    (46001, 1601, '2025-09-01'),
    (46002, 1602, '2025-09-08'),
    (46003, 1603, '2025-09-15'),
    (46004, 1604, '2025-10-06');

INSERT INTO appointments VALUES
    (5601, 1601, 46001, 'physio_assessment', 'completed', '2025-09-20 10:00:00'),
    (5602, 1601, 46001, 'physio_session',    'completed', '2025-09-24 10:00:00'),
    (5603, 1602, 46002, 'physio_assessment', 'no_show',   '2025-09-15 15:15:00'),
    (5604, 1602, 46002, 'physio_assessment', 'completed', '2025-09-26 15:15:00'),
    (5605, 1602, 46002, 'physio_session',    'completed', '2025-10-01 15:15:00'),
    (5606, 1603, 46003, 'physio_assessment', 'completed', '2025-09-22 08:00:00'),
    (5607, 1603, 46003, 'physio_session',    'completed', '2025-10-06 08:00:00'),
    (5608, 1604, 46004, 'physio_assessment', 'completed', '2025-10-30 17:30:00'),
    (5609, 1604, 46004, 'physio_session',    'completed', '2025-11-03 17:30:00');
