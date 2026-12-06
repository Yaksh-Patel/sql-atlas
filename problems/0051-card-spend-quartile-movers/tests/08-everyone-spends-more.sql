-- name: Everyone spends more, nobody moves
-- checks: Every customer doubles their spend in the second half but keeps their place, so the answer is empty: each half is ranked on its own.
INSERT INTO accounts VALUES
    (5081, 81, 'credit_card'),
    (5082, 82, 'credit_card'),
    (5083, 83, 'credit_card'),
    (5084, 84, 'credit_card'),
    (5085, 85, 'credit_card'),
    (5086, 86, 'credit_card'),
    (5087, 87, 'credit_card'),
    (5088, 88, 'credit_card');

INSERT INTO transactions VALUES
    (77001, 5081, 'debit',   210.00, '2025-01-14 12:00:00', 'Groceries'),
    (77002, 5082, 'debit',   340.00, '2025-02-03 15:00:00', 'Clothes'),
    (77003, 5083, 'debit',   480.00, '2025-02-26 10:30:00', 'Phone'),
    (77004, 5084, 'debit',   615.00, '2025-03-21 18:15:00', 'Hotel'),
    (77005, 5085, 'debit',   790.00, '2025-04-10 13:45:00', 'Furniture'),
    (77006, 5086, 'debit',   935.00, '2025-05-05 11:20:00', 'Flights'),
    (77007, 5087, 'debit',  1100.00, '2025-05-29 16:10:00', 'Laptop'),
    (77008, 5088, 'debit',  1260.00, '2025-06-24 09:55:00', 'Car repair'),
    (77009, 5081, 'debit',   420.00, '2025-07-09 12:30:00', 'Groceries'),
    (77010, 5082, 'debit',   680.00, '2025-08-01 14:40:00', 'Clothes'),
    (77011, 5083, 'debit',   960.00, '2025-08-25 10:05:00', 'Television'),
    (77012, 5084, 'debit',  1230.00, '2025-09-18 17:50:00', 'Hotel'),
    (77013, 5085, 'debit',  1580.00, '2025-10-12 13:25:00', 'Sofa'),
    (77014, 5086, 'debit',  1870.00, '2025-11-06 11:15:00', 'Flights'),
    (77015, 5087, 'debit',  2200.00, '2025-11-30 15:35:00', 'Christmas shopping'),
    (77016, 5088, 'debit',  2520.00, '2025-12-23 19:00:00', 'Holiday booking');
