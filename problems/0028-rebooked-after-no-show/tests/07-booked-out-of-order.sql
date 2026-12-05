-- name: Ids out of time order
-- checks: The first follow-up is the earliest slot, not the lowest id: appointments booked long ago can sit later in the diary.
INSERT INTO appointments VALUES
    (5003, 1601, 100, 'completed', '2024-07-12 09:00:00'),
    (5004, 1602, 101, 'completed', '2024-07-09 15:30:00'),
    (5010, 1601, 100, 'no_show',   '2024-07-01 09:00:00'),
    (5011, 1602, 101, 'no_show',   '2024-07-02 15:30:00'),
    (5012, 1601, 100, 'completed', '2024-07-04 09:00:00'),
    (5013, 1603, 102, 'no_show',   '2024-07-03 12:00:00'),
    (5014, 1603, 102, 'completed', '2024-07-15 12:00:00');
