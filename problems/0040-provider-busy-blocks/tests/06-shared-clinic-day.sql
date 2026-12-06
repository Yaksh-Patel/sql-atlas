-- name: Two clinicians on the same day
-- checks: Blocks are per provider: another clinician's overlapping appointments don't join or stretch this one's blocks.
INSERT INTO appointments VALUES
    (5500, 1600, 111, 'completed', '2024-06-20 09:00:00', 60),
    (5501, 1601, 112, 'completed', '2024-06-20 09:30:00', 60),
    (5502, 1602, 111, 'completed', '2024-06-20 10:15:00', 30),
    (5503, 1603, 112, 'completed', '2024-06-20 11:00:00', 30),
    (5504, 1604, 111, 'completed', '2024-06-20 11:00:00', 15),
    (5505, 1605, 113, 'completed', '2024-06-20 10:30:00', 15);
