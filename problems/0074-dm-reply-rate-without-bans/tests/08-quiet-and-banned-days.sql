-- name: Quiet days and days of spam
-- checks: Days whose only messages involve a banned account are left out, not shown with 0 messages; a day where nothing was answered is 0.0 and one where everything was is 100.0.
INSERT INTO users VALUES
    (4701, 'hedgerow_hal',   NULL),
    (4702, 'rag_rug_rosa',   NULL),
    (4703, 'winbig_offers',  '2025-05-01 00:00:00'),
    (4704, 'bulk_likes_co',  '2025-05-05 00:00:00');
INSERT INTO direct_messages VALUES
    (1107001, 4703, 4701, '2025-05-05 10:00:00', NULL),
    (1107002, 4701, 4703, '2025-05-05 10:02:00', 1107001),
    (1107003, 4704, 4702, '2025-05-06 14:00:00', NULL),
    (1107004, 4702, 4704, '2025-05-06 14:30:00', 1107003),
    (1107005, 4701, 4702, '2025-05-07 09:00:00', NULL),
    (1107006, 4702, 4701, '2025-05-07 09:40:00', NULL),
    (1107007, 4701, 4702, '2025-05-09 17:00:00', NULL),
    (1107008, 4702, 4701, '2025-05-09 17:05:00', 1107007),
    (1107009, 4701, 4702, '2025-05-09 17:06:00', 1107008),
    (1107010, 4702, 4701, '2025-05-10 08:00:00', 1107009),
    (1107011, 4703, 4702, '2025-05-10 08:30:00', NULL);
