-- name: Many small, few large
-- checks: Ten coffees against one flight and one hotel: the share of money is very different from the share of purchases.
INSERT INTO transactions VALUES
    (70301, 5031, 'debit',    3.40, '2025-10-01 07:45:00', 'dining', 'Bean Counter Coffee'),
    (70302, 5031, 'debit',    3.40, '2025-10-02 07:50:00', 'dining', 'Bean Counter Coffee'),
    (70303, 5031, 'debit',    3.85, '2025-10-03 07:42:00', 'dining', 'Bean Counter Coffee'),
    (70304, 5032, 'debit',    2.95, '2025-10-06 08:10:00', 'dining', 'Kettle and Crumb'),
    (70305, 5031, 'debit',    3.40, '2025-10-07 07:48:00', 'dining', 'Bean Counter Coffee'),
    (70306, 5032, 'debit',    4.10, '2025-10-08 08:05:00', 'dining', 'Kettle and Crumb'),
    (70307, 5031, 'debit',    3.40, '2025-10-09 07:51:00', 'dining', 'Bean Counter Coffee'),
    (70308, 5032, 'debit',    2.95, '2025-10-13 08:12:00', 'dining', 'Kettle and Crumb'),
    (70309, 5031, 'debit',    3.85, '2025-10-14 07:40:00', 'dining', 'Bean Counter Coffee'),
    (70310, 5032, 'debit',    4.10, '2025-10-15 08:00:00', 'dining', 'Kettle and Crumb'),
    (70311, 5033, 'debit',  689.00, '2025-10-10 13:30:00', 'travel', 'Bluewing Air'),
    (70312, 5033, 'debit',  314.50, '2025-10-11 15:00:00', 'travel', 'Quayside Hotel');
