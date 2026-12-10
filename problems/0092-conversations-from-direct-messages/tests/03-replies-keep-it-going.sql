-- name: Replies keep it going
-- checks: Two members take turns about every 40 minutes, so each one's own messages are 80 minutes apart but the pair never goes quiet for an hour: one conversation, not one per direction. Another pair has messages from one side only.
INSERT INTO direct_messages VALUES
    (1102001, 4201, 4202, '2025-07-12 10:00:00'),
    (1102002, 4202, 4201, '2025-07-12 10:40:00'),
    (1102003, 4201, 4202, '2025-07-12 11:20:00'),
    (1102004, 4202, 4201, '2025-07-12 12:00:00'),
    (1102005, 4201, 4202, '2025-07-12 12:40:00'),
    (1102006, 4202, 4201, '2025-07-12 13:20:30'),
    (1102007, 4204, 4203, '2025-07-12 18:00:00'),
    (1102008, 4204, 4203, '2025-07-12 18:05:00'),
    (1102009, 4204, 4203, '2025-07-12 18:50:00'),
    (1102010, 4204, 4203, '2025-07-12 20:30:00');
