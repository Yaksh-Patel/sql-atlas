-- name: Repeat assessments
-- checks: A second assessment inside or after the 14 days doesn't restart the 28-day clock, which runs from the first in-time assessment.
INSERT INTO referrals VALUES
    (45001, 1501, '2025-08-04'),
    (45002, 1502, '2025-08-11'),
    (45003, 1503, '2025-08-18');

INSERT INTO appointments VALUES
    (5501, 1501, 45001, 'physio_assessment', 'completed', '2025-08-06 09:00:00'),
    (5502, 1501, 45001, 'physio_assessment', 'completed', '2025-08-15 09:00:00'),
    (5503, 1501, 45001, 'physio_session',    'completed', '2025-09-10 09:00:00'),
    (5504, 1502, 45002, 'physio_assessment', 'completed', '2025-08-12 12:30:00'),
    (5505, 1502, 45002, 'physio_assessment', 'completed', '2025-08-30 12:30:00'),
    (5506, 1502, 45002, 'physio_session',    'completed', '2025-09-20 12:30:00'),
    (5507, 1503, 45003, 'physio_assessment', 'completed', '2025-08-20 11:00:00'),
    (5508, 1503, 45003, 'physio_session',    'completed', '2025-09-01 11:00:00');
