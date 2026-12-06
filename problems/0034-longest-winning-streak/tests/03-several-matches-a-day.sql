-- name: Several matches a day
-- checks: Streaks run over matches, not dates: three wins in one evening make a streak of 3, and wins on three consecutive days with a loss between them do not make a streak of 3.
INSERT INTO seasons VALUES
    (2501, '2025-01-01 00:00:00', '2025-04-01 00:00:00'),
    (2502, '2025-04-01 00:00:00', '2025-07-01 00:00:00'),
    (2503, '2025-07-01 00:00:00', '2025-10-01 00:00:00');

INSERT INTO matches VALUES
    (800301, '2025-04-14 18:00:00'),
    (800302, '2025-04-14 18:30:00'),
    (800303, '2025-04-14 19:10:00'),
    (800304, '2025-04-14 19:50:00'),
    (800305, '2025-04-15 20:00:00'),
    (800306, '2025-04-20 20:00:00'),
    (800307, '2025-04-21 12:00:00'),
    (800308, '2025-04-21 20:00:00'),
    (800309, '2025-04-22 20:00:00');

INSERT INTO match_players VALUES
    (800301, 3201, 'win'),
    (800302, 3201, 'win'),
    (800303, 3201, 'win'),
    (800304, 3201, 'loss'),
    (800304, 3202, 'win'),
    (800305, 3201, 'win'),
    (800306, 3202, 'win'),
    (800307, 3202, 'loss'),
    (800307, 3201, 'win'),
    (800308, 3202, 'win'),
    (800309, 3202, 'win');
