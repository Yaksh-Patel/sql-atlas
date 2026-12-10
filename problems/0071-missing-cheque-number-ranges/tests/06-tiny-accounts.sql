-- name: One cheque, two cheques
-- checks: Accounts with a single cheque, with the same cheque twice, or with two consecutive numbers have no gaps; an account with two cheques far apart has one long run. The answer has a single row.
INSERT INTO cheques VALUES
    (825001, 5051, 900001,  50.00, '2025-08-01 10:00:00'),
    (825002, 5052, 900100, 400.00, '2025-08-02 10:00:00'),
    (825003, 5052, 900100, 400.00, '2025-08-03 10:00:00'),
    (825004, 5053, 900200,  20.00, '2025-08-04 10:00:00'),
    (825005, 5053, 900201,  35.00, '2025-08-05 10:00:00'),
    (825006, 5054, 900300,  90.00, '2025-08-06 10:00:00'),
    (825007, 5054, 900350, 125.00, '2025-09-30 10:00:00');
