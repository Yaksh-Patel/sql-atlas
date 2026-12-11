-- name: Message ids out of time order
-- checks: Message ids don't follow sent_at here (messages queued offline were stored late); a pair's messages are still taken in time order, not id order.
INSERT INTO direct_messages VALUES
    (1108003, 4701, 4702, '2025-05-10 09:00:00'),
    (1108001, 4702, 4701, '2025-05-10 09:30:00'),
    (1108002, 4701, 4702, '2025-05-10 11:00:00'),
    (1108004, 4702, 4701, '2025-05-10 11:20:00'),
    (1108006, 4703, 4701, '2025-05-10 14:00:00'),
    (1108005, 4701, 4703, '2025-05-10 14:10:00');
