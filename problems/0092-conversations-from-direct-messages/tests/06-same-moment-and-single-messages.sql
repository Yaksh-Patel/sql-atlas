-- name: Same moment and single messages
-- checks: Two members write to each other in the same second (one conversation, both messages counted), and pairs with a single message give conversations that start and end at the same moment.
INSERT INTO direct_messages VALUES
    (1105001, 4501, 4502, '2025-03-30 21:00:00'),
    (1105002, 4502, 4501, '2025-03-30 21:00:00'),
    (1105003, 4501, 4502, '2025-03-30 21:00:40'),
    (1105004, 4502, 4501, '2025-03-30 22:00:40'),
    (1105005, 4502, 4501, '2025-03-30 22:00:40'),
    (1105006, 4503, 4501, '2025-03-30 21:30:00'),
    (1105007, 4504, 4503, '2025-03-31 07:15:00'),
    (1105008, 4503, 4504, '2025-03-31 09:00:00');
