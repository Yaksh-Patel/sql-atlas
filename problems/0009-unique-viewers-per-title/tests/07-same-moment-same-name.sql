-- name: Plays at the same moment, and a remake
-- checks: Two viewers starting a title in the same second are two plays; two titles that share a name stay separate rows.
INSERT INTO titles VALUES
    (550, 'Harbour Lights'),
    (551, 'Harbour Lights'),
    (552, 'Salt Wind');

INSERT INTO plays VALUES
    (401, 21, 550, '2024-05-01 20:00:00'),
    (402, 22, 550, '2024-05-01 20:00:00'),
    (403, 23, 550, '2024-05-02 21:15:00'),
    (404, 21, 551, '2024-05-03 19:30:00'),
    (405, 24, 552, '2024-05-03 19:30:00');
