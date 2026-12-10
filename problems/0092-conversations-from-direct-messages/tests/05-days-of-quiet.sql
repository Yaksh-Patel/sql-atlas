-- name: Days of quiet
-- checks: Gaps of 2 days and 15 minutes, 1 day 00:59:59 and 3 hours all start new conversations (the interval's hours field alone is 0 for the first two), and a conversation that crosses the clock hour and midnight stays whole.
INSERT INTO direct_messages VALUES
    (1104001, 4401, 4402, '2024-11-04 20:10:00'),
    (1104002, 4402, 4401, '2024-11-04 20:25:00'),
    (1104003, 4401, 4402, '2024-11-06 20:40:00'),
    (1104004, 4402, 4401, '2024-11-06 20:55:00'),
    (1104005, 4401, 4402, '2024-11-07 21:54:59'),
    (1104006, 4402, 4401, '2024-11-08 00:54:59'),
    (1104007, 4403, 4401, '2024-11-04 23:50:00'),
    (1104008, 4401, 4403, '2024-11-05 00:10:00'),
    (1104009, 4403, 4401, '2024-11-05 00:55:00'),
    (1104010, 4401, 4403, '2024-11-05 01:30:00');
