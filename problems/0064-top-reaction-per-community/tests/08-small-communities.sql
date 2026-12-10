-- name: Small communities
-- checks: Communities with a single post, one where every key of that post ties, and the same total topping two different communities: each is ranked on its own.
INSERT INTO communities VALUES
    (212, 'Cacti Collectors', '2025-04-01 09:00:00'),
    (201, 'Allotment Growers', '2023-02-11 09:30:00'),
    (202, 'Sourdough Circle', '2023-03-05 18:12:44');

INSERT INTO posts VALUES
    (600001, 212, 4117, 'photo', '2025-06-01 18:08:12', '{"love": 2, "like": 2, "wow": 2}'),
    (600002, 201, 4023, 'text', '2025-06-07 10:15:51', '{"helpful": 5, "like": 3}'),
    (600003, 202, 4260, 'photo', '2025-06-14 18:41:01', '{"like": 5}'),
    (600004, 202, 4236, 'link', '2025-06-21 20:24:31', '{"love": "5"}');
