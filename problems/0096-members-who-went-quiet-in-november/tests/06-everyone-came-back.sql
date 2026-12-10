-- name: Everyone kept posting
-- checks: Every active member who posted in October also posted in November, so the answer has no rows; a deactivated account and a post late on 30 November must not sneak onto the list.
INSERT INTO users VALUES
    (4501, 'rag_rug_rosa',  'active'),
    (4502, 'beekeeper_bo',  'active'),
    (4503, 'winter_wool',   'deactivated'),
    (4504, 'quince_quinn',  'active');
INSERT INTO posts VALUES
    (605001, 4501, '2025-10-03 10:00:00'),
    (605002, 4501, '2025-11-03 10:00:00'),
    (605003, 4502, '2025-10-26 15:00:00'),
    (605004, 4502, '2025-11-30 19:45:00'),
    (605005, 4503, '2025-10-02 09:00:00'),
    (605006, 4504, '2025-09-29 09:00:00'),
    (605007, 4504, '2025-11-10 09:00:00');
