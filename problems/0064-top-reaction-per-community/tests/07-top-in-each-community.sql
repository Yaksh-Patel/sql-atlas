-- name: A top reaction in every community
-- checks: Each community has its own top reaction, with totals far apart between communities: ranking over the whole table instead of within each community keeps only one.
INSERT INTO communities VALUES
    (208, 'Bonsai Beginners', '2024-08-03 10:05:00'),
    (209, 'Seed Swappers', '2024-11-21 08:00:00'),
    (210, 'Quilting Bee', '2025-01-30 19:15:00'),
    (211, 'Pickling Pantry', '2025-03-12 13:33:13');

INSERT INTO posts VALUES
    (600001, 208, 4166, 'photo', '2025-06-01 18:41:03', '{"like": 120, "love": 45}'),
    (600002, 208, 4038, 'poll', '2025-06-04 09:23:37', '{"like": 80}'),
    (600003, 209, 4030, 'poll', '2025-06-08 12:02:05', '{"helpful": 3, "like": 1}'),
    (600004, 209, 4223, 'link', '2025-06-12 08:15:05', '{"helpful": 2}'),
    (600005, 210, 4283, 'link', '2025-06-16 07:52:36', '{"laugh": 15, "like": 14}'),
    (600006, 210, 4064, 'photo', '2025-06-20 07:36:37', '{"wow": 9}'),
    (600007, 211, 4204, 'text', '2025-06-24 13:02:35', '{"sad": 1}');
