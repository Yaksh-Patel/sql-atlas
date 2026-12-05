-- name: One viewer rewatches a title many times
-- checks: Six plays by the same viewer count as one viewer and six plays; every title has been played.
INSERT INTO titles VALUES
    (510, 'Ice Road Choir'),
    (511, 'Moth Season'),
    (512, 'Slow Water');

INSERT INTO plays VALUES
    (101, 12, 510, '2024-06-01 20:00:00'),
    (102, 12, 510, '2024-06-02 20:05:00'),
    (103, 12, 510, '2024-06-03 20:10:00'),
    (104, 12, 510, '2024-06-04 20:00:00'),
    (105, 12, 510, '2024-06-05 21:30:00'),
    (106, 12, 510, '2024-06-06 19:45:00'),
    (107, 14, 511, '2024-06-02 18:00:00'),
    (108, 15, 511, '2024-06-03 18:30:00'),
    (109, 14, 512, '2024-06-04 09:15:00'),
    (110, 14, 512, '2024-06-04 09:50:00');
