-- name: Sample
-- checks: The example from the statement: members quiet in November with one to three October posts, one who posted late on 31 October, one back in December, one who posted in November 2024 (not 2025), a deactivated account, and members who posted in November.
INSERT INTO users VALUES
    (4001, 'bramble_jo',     'active'),
    (4002, 'quiltwren',      'active'),
    (4003, 'seedswap_ali',   'active'),
    (4004, 'kiln_and_clay',  'deactivated'),
    (4005, 'herbspiral',     'active'),
    (4006, 'loom_lark',      'active'),
    (4007, 'pickle_pantry',  'active'),
    (4008, 'moss_and_stone', 'active'),
    (4009, 'bonsai_bea',     'active');
INSERT INTO posts VALUES
    (600001, 4001, '2025-10-03 08:12:00'),
    (600002, 4001, '2025-10-15 19:40:31'),
    (600003, 4001, '2025-10-28 07:05:00'),
    (600004, 4001, '2024-10-20 12:00:00'),
    (600005, 4002, '2025-10-05 11:00:00'),
    (600006, 4002, '2025-11-02 09:30:00'),
    (600007, 4003, '2025-10-31 18:20:44'),
    (600008, 4004, '2025-10-10 14:00:00'),
    (600009, 4004, '2025-10-12 16:45:00'),
    (600010, 4005, '2025-09-20 10:10:10'),
    (600011, 4005, '2025-12-04 08:00:00'),
    (600012, 4006, '2025-10-09 13:00:00'),
    (600013, 4006, '2025-11-30 21:02:00'),
    (600014, 4007, '2025-10-02 09:00:00'),
    (600015, 4007, '2025-10-22 20:15:00'),
    (600016, 4007, '2025-12-01 10:00:00'),
    (600017, 4008, '2025-10-17 17:17:00'),
    (600018, 4008, '2024-11-11 11:00:00'),
    (600019, 4009, '2024-10-06 15:30:00');
