-- name: Other years
-- checks: October and November of 2023 and 2024 don't matter: a November 2024 post doesn't rule anyone out, an October 2024 post alone doesn't qualify, and old October posts aren't added to the count.
INSERT INTO users VALUES
    (4201, 'jam_and_chutney', 'active'),
    (4202, 'woodturner_kit',  'active'),
    (4203, 'cactus_carmen',   'active'),
    (4204, 'balcony_herbs',   'active');
INSERT INTO posts VALUES
    (602001, 4201, '2025-10-08 09:00:00'),
    (602002, 4201, '2024-11-19 10:00:00'),
    (602003, 4201, '2023-11-03 18:00:00'),
    (602004, 4202, '2025-10-12 14:00:00'),
    (602005, 4202, '2024-10-12 14:00:00'),
    (602006, 4202, '2023-10-12 14:00:00'),
    (602007, 4203, '2024-10-30 20:00:00'),
    (602008, 4203, '2025-01-15 09:00:00'),
    (602009, 4204, '2025-10-01 07:45:00'),
    (602010, 4204, '2025-10-02 07:45:00'),
    (602011, 4204, '2025-11-18 07:45:00');
