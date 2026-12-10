-- name: Communities with nothing to show
-- checks: Communities whose posts are all {}, whose tallies are all 0, or all null, and one with no posts, get no rows; only the community with a real total appears.
INSERT INTO communities VALUES
    (203, 'Knit & Natter', '2023-06-20 11:00:00'),
    (204, 'Balcony Herbs', '2023-09-14 07:45:10'),
    (205, 'Jam & Chutney', '2024-01-08 20:20:00'),
    (206, 'Pressed Flowers', '2024-02-29 12:00:00'),
    (207, 'Woodturning Corner', '2024-05-17 16:40:33');

INSERT INTO posts VALUES
    (600001, 203, 4294, 'text', '2025-06-01 21:48:16', '{}'),
    (600002, 203, 4019, 'text', '2025-06-04 10:42:37', '{}'),
    (600003, 204, 4241, 'photo', '2025-06-07 16:49:01', '{"like": 0, "love": 0}'),
    (600004, 204, 4140, 'link', '2025-06-10 12:46:55', '{"like": 0}'),
    (600005, 205, 4212, 'poll', '2025-06-13 09:12:36', '{"wow": null}'),
    (600006, 205, 4284, 'photo', '2025-06-16 08:54:27', '{"like": null, "sad": null}'),
    (600007, 205, 4172, 'text', '2025-06-19 17:51:26', '{}'),
    (600008, 207, 4129, 'link', '2025-06-22 09:48:12', '{"helpful": 2, "like": 0}'),
    (600009, 207, 4150, 'text', '2025-06-25 07:37:57', '{}');
