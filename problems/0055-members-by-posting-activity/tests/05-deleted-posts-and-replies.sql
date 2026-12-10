-- name: Deleted posts and replies
-- checks: Replies count like any post; deleted posts never count, so a member whose only October post was deleted is in none, and deletions can move a member down from regular.
INSERT INTO users VALUES
    (4401, 'reply_guy_ray', 'GB', '2024-08-08 08:08:08', 'active'),
    (4402, 'second_thoughts', 'IE', '2024-10-10 10:10:10', 'active'),
    (4403, 'tidy_up_tess',  'GB', '2025-04-04 16:40:00', 'active'),
    (4404, 'steady_stitch', 'US', '2023-12-12 12:12:12', 'active');

INSERT INTO posts VALUES
    (600401, 4401, 'text',  '2025-10-02 09:15:00', NULL),
    (600402, 4401, 'text',  '2025-10-02 09:40:21', NULL),
    (600403, 4401, 'text',  '2025-10-03 18:22:47', NULL),
    (600404, 4402, 'photo', '2025-10-06 07:30:00', '2025-10-06 07:31:15'),
    (600405, 4403, 'photo', '2025-10-12 13:00:00', NULL),
    (600406, 4403, 'text',  '2025-10-13 13:00:00', '2025-12-01 09:00:00'),
    (600407, 4403, 'link',  '2025-10-14 13:00:00', '2025-10-20 21:45:10'),
    (600408, 4404, 'poll',  '2025-10-21 19:05:33', NULL),
    (600409, 4404, 'text',  '2025-10-22 08:44:02', NULL),
    (600410, 4404, 'text',  '2025-10-29 15:16:29', NULL);
