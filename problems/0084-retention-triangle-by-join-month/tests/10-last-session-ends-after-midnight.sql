-- name: Latest session ends after midnight
-- checks: The latest session starts at 23:40 on 30 August and ends at 00:25 on 31 August; the cut-off is the day it started, so August is not observable yet and its column is blank.
INSERT INTO players VALUES
    (3801, 'ashgrove', '2025-07-04 10:00:00');

INSERT INTO sessions VALUES
    (58001, 3801, '2025-07-04 10:05:00', '2025-07-04 10:40:00'),
    (58002, 3801, '2025-08-30 23:40:00', '2025-08-31 00:25:00');
