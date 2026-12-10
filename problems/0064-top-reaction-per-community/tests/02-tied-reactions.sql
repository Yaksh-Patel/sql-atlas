-- name: Tied top reactions
-- checks: Two and three reactions tie on the highest total: each gets its own row, in alphabetical order; a reaction just below the tie does not.
INSERT INTO communities VALUES
    (206, 'Pressed Flowers', '2024-02-29 12:00:00'),
    (207, 'Woodturning Corner', '2024-05-17 16:40:33'),
    (208, 'Bonsai Beginners', '2024-08-03 10:05:00');

INSERT INTO posts VALUES
    (600001, 206, 4029, 'text', '2025-06-01 08:23:53', '{"like": 7, "love": 2}'),
    (600002, 206, 4087, 'photo', '2025-06-04 14:38:13', '{"love": 5, "wow": 6}'),
    (600003, 206, 4019, 'poll', '2025-06-07 11:27:40', '{"wow": 1, "like": 0}'),
    (600004, 207, 4202, 'poll', '2025-06-11 17:34:59', '{"helpful": 4, "like": 4, "laugh": 4}'),
    (600005, 207, 4228, 'poll', '2025-06-14 14:57:02', '{"sad": 3}'),
    (600006, 208, 4015, 'photo', '2025-06-17 20:59:20', '{"like": 10}'),
    (600007, 208, 4195, 'link', '2025-06-21 22:10:35', '{"love": 9}'),
    (600008, 208, 4091, 'photo', '2025-06-24 13:01:11', '{"love": 1, "laugh": 2}');
