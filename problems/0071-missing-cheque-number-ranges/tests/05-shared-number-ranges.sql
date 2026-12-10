-- name: Accounts with overlapping numbers
-- checks: Three accounts whose chequebooks use overlapping and adjacent numbers: one account's numbers fill another account's gap, and one account starts just after another ends, so a gap must never be judged across accounts.
INSERT INTO cheques VALUES
    (824001, 5041, 100500, 200.00, '2025-07-01 10:00:00'),
    (824002, 5041, 100502,  45.00, '2025-07-02 10:00:00'),
    (824003, 5041, 100504,  80.00, '2025-07-03 10:00:00'),
    (824004, 5042, 100501,  12.00, '2025-07-01 11:00:00'),
    (824005, 5042, 100503,  95.00, '2025-07-04 11:00:00'),
    (824006, 5042, 100504,  30.00, '2025-07-05 11:00:00'),
    (824007, 5043, 100507, 610.00, '2025-07-02 12:00:00'),
    (824008, 5043, 100508,  70.00, '2025-07-06 12:00:00'),
    (824009, 5043, 100511,  25.00, '2025-07-08 12:00:00');
