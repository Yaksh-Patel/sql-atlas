-- name: Sample
-- checks: The example from the statement: members with no October posts, a post late on 31 October, a deleted post, a deactivated account and a member who joined in November.
INSERT INTO users VALUES
    (4001, 'fern_and_fable',  'GB', '2024-03-14 09:12:40', 'active'),
    (4002, 'loomlight',       'IE', '2024-07-02 18:45:03', 'active'),
    (4003, 'potting_shed_jo', 'GB', '2023-11-20 07:30:55', 'active'),
    (4004, 'crumb_theory',    'NZ', '2025-01-09 21:04:17', 'active'),
    (4005, 'quiet_quilter',   'CA', '2023-05-28 13:22:09', 'deactivated'),
    (4006, 'saltmarsh_sam',   'GB', '2025-11-03 10:15:00', 'active'),
    (4007, 'bramble_jam',     'AU', '2024-09-30 16:58:41', 'active'),
    (4008, 'tidy_tendrils',   'US', '2025-02-11 08:40:26', 'active'),
    (4009, 'woolgathering',   'GB', '2025-10-12 19:03:38', 'active'),
    (4010, 'clay_and_kiln',   'DE', '2024-12-01 12:00:00', 'active'),
    (4011, 'pickle_jar_pat',  'GB', '2024-04-18 14:27:52', 'active');

INSERT INTO posts VALUES
    (600001, 4001, 'photo', '2025-10-02 08:14:33', NULL),
    (600002, 4001, 'text',  '2025-10-11 19:40:05', NULL),
    (600003, 4001, 'link',  '2025-10-27 07:05:58', NULL),
    (600004, 4002, 'photo', '2025-10-05 12:31:20', NULL),
    (600005, 4002, 'poll',  '2025-10-19 20:02:47', NULL),
    (600006, 4003, 'text',  '2025-09-28 17:48:12', NULL),
    (600007, 4004, 'photo', '2025-10-08 06:59:01', NULL),
    (600008, 4004, 'text',  '2025-10-09 22:13:36', '2025-10-10 07:00:00'),
    (600009, 4004, 'text',  '2025-10-23 11:26:44', NULL),
    (600010, 4005, 'photo', '2025-10-03 15:35:29', NULL),
    (600011, 4005, 'text',  '2025-10-14 09:10:10', NULL),
    (600012, 4006, 'photo', '2025-11-04 13:42:18', NULL),
    (600013, 4007, 'text',  '2025-10-07 18:20:00', NULL),
    (600014, 4007, 'photo', '2025-10-22 10:47:39', NULL),
    (600015, 4007, 'link',  '2025-10-31 21:15:06', NULL),
    (600016, 4009, 'photo', '2025-10-12 19:30:00', NULL),
    (600017, 4010, 'text',  '2025-10-16 14:08:53', NULL),
    (600018, 4011, 'photo', '2025-11-01 08:00:00', NULL);
