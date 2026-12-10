-- name: Dispatches across three and four lots
-- checks: A dispatch of 170 boxes takes the rest of one lot, two whole lots and part of a fourth; a dispatch of 20 bags of cable ties takes all of two small lots and part of a third; the next dispatch picks up where it stopped.
INSERT INTO stock_lots VALUES
    (311, 'BOX-M',   '2025-04-01 09:00:00', 100, 0.85),
    (312, 'BOX-M',   '2025-04-03 09:00:00',  50, 0.92),
    (313, 'BOX-M',   '2025-04-04 10:00:00',  40, 0.88),
    (314, 'BOX-M',   '2025-04-07 09:30:00',  60, 0.95),
    (315, 'BOX-M',   '2025-04-08 09:00:00', 200, 0.90),
    (321, 'TIE-300', '2025-04-01 12:00:00',  10, 3.20),
    (322, 'TIE-300', '2025-04-02 12:00:00',   5, 3.35),
    (323, 'TIE-300', '2025-04-03 12:00:00',   8, 3.10);
INSERT INTO stock_dispatches VALUES
    (911, 'BOX-M',   2, '2025-04-02 07:30:00',  80),
    (912, 'BOX-M',   7, '2025-04-09 07:30:00', 170),
    (913, 'BOX-M',   3, '2025-04-10 07:45:00',  30),
    (921, 'TIE-300', 5, '2025-04-04 08:00:00',  20),
    (922, 'TIE-300', 8, '2025-04-05 08:10:00',   3);
