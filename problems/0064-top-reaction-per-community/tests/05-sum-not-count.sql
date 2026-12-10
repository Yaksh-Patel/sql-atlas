-- name: Summing, not counting
-- checks: One post with 40 likes beats six posts with 1 laugh each: totals add up the tallies, not the number of posts that have the key.
INSERT INTO communities VALUES
    (201, 'Allotment Growers', '2023-02-11 09:30:00'),
    (202, 'Sourdough Circle', '2023-03-05 18:12:44');

INSERT INTO posts VALUES
    (600001, 201, 4131, 'photo', '2025-06-01 22:01:53', '{"like": 40}'),
    (600002, 201, 4239, 'photo', '2025-06-03 07:57:10', '{"laugh": 1}'),
    (600003, 201, 4058, 'photo', '2025-06-06 21:55:15', '{"laugh": 1}'),
    (600004, 201, 4195, 'poll', '2025-06-09 09:36:15', '{"laugh": 1, "like": 0}'),
    (600005, 201, 4007, 'photo', '2025-06-11 19:17:11', '{"laugh": 1}'),
    (600006, 201, 4200, 'photo', '2025-06-14 08:08:39', '{"laugh": 1}'),
    (600007, 201, 4228, 'photo', '2025-06-17 10:00:55', '{"laugh": 1}'),
    (600008, 202, 4003, 'photo', '2025-06-19 12:10:55', '{"love": 3, "wow": 1}'),
    (600009, 202, 4086, 'photo', '2025-06-22 16:12:34', '{"wow": 1}'),
    (600010, 202, 4105, 'photo', '2025-06-25 12:57:24', '{"wow": 1}');
