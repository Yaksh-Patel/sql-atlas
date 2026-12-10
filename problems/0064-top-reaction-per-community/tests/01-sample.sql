-- name: Sample
-- checks: The example from the statement: a tally stored as a string decides the top, a tie, a reaction with only null tallies, a community with only {} and 0, and a community with no posts.
INSERT INTO communities VALUES
    (201, 'Allotment Growers', '2023-02-11 09:30:00'),
    (202, 'Sourdough Circle', '2023-03-05 18:12:44'),
    (203, 'Knit & Natter', '2023-06-20 11:00:00'),
    (204, 'Balcony Herbs', '2023-09-14 07:45:10'),
    (205, 'Jam & Chutney', '2024-01-08 20:20:00');

INSERT INTO posts VALUES
    (600001, 201, 4069, 'poll', '2025-06-01 08:16:07', '{"like": 12, "laugh": 3}'),
    (600002, 202, 4254, 'link', '2025-06-03 21:41:24', '{"love": 5, "like": 2}'),
    (600003, 203, 4108, 'text', '2025-06-05 21:01:57', '{"wow": null}'),
    (600004, 201, 4200, 'link', '2025-06-07 06:44:28', '{"like": 4, "helpful": 9}'),
    (600005, 204, 4137, 'photo', '2025-06-10 09:57:20', '{}'),
    (600006, 202, 4016, 'text', '2025-06-12 06:41:34', '{"like": 3, "wow": 2}'),
    (600007, 201, 4005, 'link', '2025-06-14 12:27:46', '{"helpful": "8", "wow": 1}'),
    (600008, 203, 4015, 'poll', '2025-06-16 13:48:28', '{"like": 2}'),
    (600009, 204, 4254, 'poll', '2025-06-19 13:22:14', '{"like": 0}'),
    (600010, 201, 4113, 'link', '2025-06-21 15:59:01', '{}'),
    (600011, 202, 4214, 'poll', '2025-06-23 09:11:40', '{"love": 1, "like": 1}'),
    (600012, 203, 4152, 'text', '2025-06-25 16:57:46', '{"sad": null, "like": 1}');
