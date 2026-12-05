-- name: Cancelled rebookings and repeat no-shows
-- checks: Cancelled appointments are skipped; a follow-up that was missed again still counts, and is itself followed up.
INSERT INTO appointments VALUES
    (5000, 1701, 100, 'no_show',   '2025-06-02 09:00:00'),
    (5001, 1701, 100, 'cancelled', '2025-06-04 09:00:00'),
    (5002, 1701, 100, 'cancelled', '2025-06-05 09:00:00'),
    (5003, 1701, 100, 'no_show',   '2025-06-09 09:00:00'),
    (5004, 1701, 100, 'completed', '2025-06-16 09:00:00'),
    (5005, 1702, 101, 'no_show',   '2025-06-03 14:00:00'),
    (5006, 1702, 101, 'cancelled', '2025-06-06 14:00:00');
