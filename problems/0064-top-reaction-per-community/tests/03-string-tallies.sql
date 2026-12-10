-- name: Tallies stored as strings
-- checks: Tallies written as JSON strings ("12", "9") count as numbers, mixed with ordinary JSON numbers for the same reaction; dropping them changes the top.
INSERT INTO communities VALUES
    (209, 'Seed Swappers', '2024-11-21 08:00:00'),
    (210, 'Quilting Bee', '2025-01-30 19:15:00');

INSERT INTO posts VALUES
    (600001, 209, 4122, 'poll', '2025-06-01 10:23:58', '{"like": "12", "love": 5}'),
    (600002, 209, 4243, 'poll', '2025-06-05 08:38:00', '{"like": "9", "love": 7}'),
    (600003, 209, 4241, 'photo', '2025-06-10 13:12:45', '{"love": 6}'),
    (600004, 210, 4241, 'poll', '2025-06-14 21:25:40', '{"helpful": "10"}'),
    (600005, 210, 4078, 'photo', '2025-06-19 10:55:59', '{"helpful": "9", "like": 11}'),
    (600006, 210, 4268, 'link', '2025-06-23 06:42:49', '{"like": 6, "laugh": "3"}');
