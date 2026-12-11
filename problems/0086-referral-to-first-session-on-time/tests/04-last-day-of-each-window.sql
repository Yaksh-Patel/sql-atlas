-- name: Last day of each window
-- checks: Assessments late on day 14 and sessions late on day 28 still count, day 15 and day 29 don't (not even at 00:00:00), across a year end and a February: catches windows that stop at midnight or run into the next day.
INSERT INTO referrals VALUES
    (43001, 1301, '2024-12-22'),
    (43002, 1302, '2025-01-10'),
    (43003, 1303, '2025-01-15'),
    (43004, 1304, '2025-01-31'),
    (43005, 1305, '2025-01-02'),
    (43006, 1306, '2025-06-02'),
    (43007, 1307, '2025-06-02');

INSERT INTO appointments VALUES
    (5301, 1301, 43001, 'physio_assessment', 'completed', '2025-01-05 16:30:00'),
    (5302, 1301, 43001, 'physio_session',    'completed', '2025-02-02 18:00:00'),
    (5303, 1302, 43002, 'physio_assessment', 'completed', '2025-01-25 08:00:00'),
    (5304, 1302, 43002, 'physio_session',    'completed', '2025-01-28 08:00:00'),
    (5305, 1303, 43003, 'physio_assessment', 'completed', '2025-01-29 07:00:00'),
    (5306, 1303, 43003, 'physio_session',    'completed', '2025-02-27 07:15:00'),
    (5307, 1304, 43004, 'physio_assessment', 'completed', '2025-02-14 13:00:00'),
    (5308, 1304, 43004, 'physio_session',    'completed', '2025-03-14 20:45:00'),
    (5309, 1305, 43005, 'physio_assessment', 'completed', '2025-01-02 07:00:00'),
    (5310, 1305, 43005, 'physio_session',    'completed', '2025-01-30 12:00:00'),
    (5311, 1306, 43006, 'physio_assessment', 'completed', '2025-06-17 00:00:00'),
    (5312, 1307, 43007, 'physio_assessment', 'completed', '2025-06-03 09:00:00'),
    (5313, 1307, 43007, 'physio_session',    'completed', '2025-07-02 00:00:00');
