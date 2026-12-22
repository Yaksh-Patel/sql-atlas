-- name: Sample
-- checks: The example data: a fall of exactly a third, one a penny short, a customer who stopped, one with a month of no purchases, one with no earlier purchases, one who moved to a second card, a refund, rent, and purchases in the unfinished month.
INSERT INTO customers VALUES
    (1, 'Amara Osei'),
    (2, 'Jonah Whitlock'),
    (3, 'Petra Vasik'),
    (4, 'Luis Carrasco'),
    (5, 'Ingrid Solheim'),
    (6, 'Femi Balogun');

INSERT INTO accounts VALUES
    (5001, 1, 'credit_card'),
    (5002, 2, 'credit_card'),
    (5003, 3, 'current'),
    (5004, 4, 'credit_card'),
    (5005, 5, 'credit_card'),
    (5006, 6, 'credit_card'),
    (5007, 6, 'current');

INSERT INTO transactions VALUES
    (70001, 5001, 'debit', 500.00, '2025-03-08 12:10:00', 'groceries'),
    (70002, 5002, 'debit', 900.00, '2025-03-15 09:00:00', 'travel'),
    (70003, 5003, 'debit', 240.00, '2025-03-20 18:30:00', 'dining'),
    (70004, 5006, 'debit', 300.00, '2025-04-02 10:00:00', 'fuel'),
    (70005, 5001, 'debit', 400.00, '2025-04-19 12:10:00', 'groceries'),
    (70006, 5004, 'debit', 750.00, '2025-04-23 14:20:00', 'travel'),
    (70007, 5003, 'debit', 60.50, '2025-05-31 21:15:00', 'dining'),
    (70008, 5002, 'debit', 600.01, '2025-06-10 09:00:00', 'online_retail'),
    (70009, 5003, 'credit', 60.50, '2025-06-12 11:00:00', 'dining'),
    (70010, 5001, 'debit', 350.00, '2025-07-01 12:10:00', 'groceries'),
    (70011, 5007, 'debit', 320.00, '2025-07-05 10:00:00', 'fuel'),
    (70012, 5005, 'debit', 410.00, '2025-07-14 16:45:00', 'health'),
    (70013, 5003, 'debit', 1150.00, '2025-08-01 09:00:00', NULL),
    (70014, 5004, 'debit', 130.00, '2025-08-06 14:20:00', 'travel'),
    (70015, 5001, 'debit', 250.00, '2025-08-31 19:40:00', 'dining'),
    (70016, 5003, 'debit', 85.00, '2025-09-02 18:30:00', 'dining'),
    (70017, 5004, 'debit', 700.00, '2025-09-04 08:05:00', 'travel'),
    (70018, NULL, 'credit', 150.00, '2025-09-09 11:12:00', NULL);
