-- name: A player who joined after the last session
-- checks: The cut-off comes from sessions only: a player joining on 31 August, after the latest session started on 30 August, doesn't make August observable.
INSERT INTO players VALUES
    (3901, 'bracken',  '2025-07-04 10:00:00'),
    (3902, 'larkspur', '2025-08-31 09:00:00');

INSERT INTO sessions VALUES
    (59001, 3901, '2025-07-04 10:05:00', '2025-07-04 10:40:00'),
    (59002, 3901, '2025-08-30 20:00:00', '2025-08-30 20:30:00');
