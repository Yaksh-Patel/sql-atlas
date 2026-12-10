-- name: Cancelled and missed appointments
-- checks: No-shows and cancellations inside the windows, with the completed appointments only coming late: only completed appointments count.
INSERT INTO referrals VALUES
    (42001, 1201, '2025-06-02'),
    (42002, 1202, '2025-06-03'),
    (42003, 1203, '2025-06-10'),
    (42004, 1204, '2025-06-16');

INSERT INTO appointments VALUES
    (5201, 1201, 42001, 'physio_assessment', 'no_show',   '2025-06-05 09:00:00'),
    (5202, 1201, 42001, 'physio_assessment', 'completed', '2025-06-20 09:00:00'),
    (5203, 1202, 42002, 'physio_assessment', 'completed', '2025-06-06 11:00:00'),
    (5204, 1202, 42002, 'physio_session',    'cancelled', '2025-06-10 11:00:00'),
    (5205, 1202, 42002, 'physio_session',    'no_show',   '2025-06-17 11:00:00'),
    (5206, 1202, 42002, 'physio_session',    'completed', '2025-07-08 11:00:00'),
    (5207, 1203, 42003, 'physio_assessment', 'cancelled', '2025-06-12 15:45:00'),
    (5208, 1204, 42004, 'physio_assessment', 'completed', '2025-06-18 08:30:00'),
    (5209, 1204, 42004, 'physio_session',    'completed', '2025-06-25 08:30:00');
